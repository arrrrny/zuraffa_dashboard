This page specifies the wire-level contract that binds the Flutter host application to its native persistence backends across the `zuraffa_dashboard` federated plugin family. It documents the single shared channel name, the four-method roster with exact argument and result shapes, the JSON tile schema that travels over the wire, and the dispatch and error semantics that Kotlin (Android) and Swift (iOS/macOS) implementations must honor. The contract is deliberately narrow: native code treats stored payloads as **opaque JSON**, so the wire format remains stable even as the typed domain model evolves in the core package. Everything here is derived from the interface driver, the codec helpers, the native plugins, and the generated `toJson`/`fromJson` companions — no behavior is inferred beyond what those files encode.

Sources: [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L1-L17), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L74-L92)

## Single-Channel Topology
The protocol uses exactly **one** `MethodChannel`, named `zuraffa_dashboard`, shared verbatim by every platform package. There is no per-method or per-platform channel fan-out; the channel name is a hard-coded constant on both the Dart and native sides, and the federated `registerWith()` functions never re-declare it — they only swap the platform instance. This mirrors the sibling Zuraffa plugins, which the contract explicitly cites as the design precedent. Because the name is identical everywhere, a single mock handler in tests intercepts the entire protocol, and a native SDK compiled against a newer contract still speaks the same channel.

The diagram below shows the topology: one Dart client half drives the channel, the platform interface selects the active backend, and each native plugin registers a handler on the same name.

```mermaid
graph TD
    App["Flutter Host App"] --> Adapter["MethodChannelDashboardAdapter<br/>(DashboardPort bridge)"]
    Adapter --> Platform["ZuraffaDashboardPlatform.instance"]
    Platform --> Client["MethodChannelZuraffaDashboard<br/>channel = 'zuraffa_dashboard'"]
    Client <-->|"MethodChannel(name: zuraffa_dashboard)"| Android["Kotlin ZuraffaDashboardPlugin<br/>SharedPreferences"]
    Client <-->|"same channel name"| iOS["Swift ZuraffaDashboardPlugin<br/>NSUserDefaults"]
    Client <-->|"same channel name"| macOS["Swift ZuraffaDashboardPlugin<br/>NSUserDefaults"]
    Default["DefaultZuraffaDashboardPlatform<br/>(no-op fallback)"] -.->|"pre-registration"| Platform
```

Sources: [method_channel_zuraffa_dashboard.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_zuraffa_dashboard.dart#L9-L12), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L80-L81), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L44-L46)

## Method Roster and Argument/Result Contract
The protocol exposes four methods, each mapping to a single persistence operation keyed by dashboard id. Arguments always travel as a **positional list** (never named maps); `loadLayouts` and `removeAll` carry no arguments at all. The result of `loadLayouts` is a `Map<String, Object?>` from dashboard id to a tile list, while every mutating method returns `void` (`null` on the native side). The table below is the authoritative roster; the "missing key" nuance matters — an absent dashboard id in the returned map means *never saved*, which is distinct from a present key with an empty list.

| Method | Arguments (positional list) | Result | Absent-key / no-op semantics |
|--------|-----------------------------|--------|------------------------------|
| `loadLayouts` | none | `Map<String, List<Object?>>` (dashboardId → tile list) | Empty map = nothing persisted; missing key = never saved |
| `saveLayout` | `[String dashboardId, List<Map> tiles]` | `void` (error on persistence failure) | Overwrites the stored layout for that id atomically |
| `removeLayout` | `[String dashboardId]` | `void` | No-op when the id is absent |
| `removeAll` | none | `void` | Removes every prefixed entry |

Sources: [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L12-L23), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L8-L12)

## Wire Value Encoding: The Tile JSON Schema
Layout payloads are JSON maps of the form `{dashboardId: [tile, …]}`, where each tile is serialized through its generated `toJson`. The wire tile is a flat object with six fields; `placement` is itself a nested object of four integer coordinates. Crucially, `type` is a **plain string** on the wire — the typed enum lives only in the core package, so the native side never needs to understand tile semantics. The schema below is the exact shape produced by the generated companions and consumed on decode; `config` is an open string-keyed map that carries arbitrary per-tile data.

```json
{
  "id": "tile.sales",
  "type": "chart.sales",
  "title": "Sales",
  "placement": { "row": 0, "column": 0, "rowSpan": 1, "colSpan": 2 },
  "enabled": true,
  "config": { "metric": "revenue" }
}
```

The field-level contract, derived from the generated code, is as follows. Note that placement coordinates decode via `(v as num).toInt()`, so numeric values arriving as `double` over the wire are accepted and coerced.

| Field | Wire type | Decoder behavior |
|-------|-----------|------------------|
| `id` | `String` | Cast directly to `String` |
| `type` | `String` | Plain string; enum resolution deferred to core |
| `title` | `String` | Cast directly to `String` |
| `placement` | nested object | Recursively decoded to `TilePlacement` |
| `placement.row` / `column` / `rowSpan` / `colSpan` | number | `(v as num).toInt()` — accepts int or double |
| `enabled` | `bool` | Cast directly to `bool` |
| `config` | `Map<String, dynamic>` | Open map, forwarded untouched |

Sources: [dashboard_tile.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.g.dart#L9-L33), [tile_placement.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.g.dart#L9-L26), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L6-L10)

## Request/Response Flow
The round-trip for a save is asymmetric with the read path: writes serialize typed tiles to wire maps on the Dart side and persist them as an opaque JSON string on the native side; reads parse the stored JSON back into generic maps and hand them to the adapter, which decodes them into typed tiles. The sequence below traces `saveLayout` end to end, showing where the dashboard id leads the argument list and where the native side wraps the tile list into a JSON array string.

```mermaid
sequenceDiagram
    participant App as Host App
    participant Adapter as MethodChannelDashboardAdapter
    participant Client as MethodChannelZuraffaDashboard
    participant Native as Native Plugin (Kotlin/Swift)
    participant Store as SharedPreferences / NSUserDefaults

    App->>Adapter: saveLayout(id, List<DashboardTile>)
    Adapter->>Adapter: tile.toJson() for each tile
    Adapter->>Client: saveLayout(id, List<Object?> wireTiles)
    Client->>Native: invokeMethod('saveLayout', [id, wireTiles])
    Native->>Native: JSONArray / JSONSerialization.encode(wireTiles)
    Native->>Store: putString / set("zuraffa_dashboard." + id, json)
    Native-->>Client: result.success(null)
    Client-->>Adapter: void
    Adapter-->>App: void
```

Sources: [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L32-L38), [method_channel_zuraffa_dashboard.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_zuraffa_dashboard.dart#L22-L28), [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L50-L70)

## The Dart Client Half
`MethodChannelZuraffaDashboard` is the client driver: it holds the single static `MethodChannel('zuraffa_dashboard')` and translates each interface method into one `invokeMethod` call. `saveLayout` is the only method that shapes its arguments — it emits a two-element list `[dashboardId, DashboardWire.encodeTiles(tiles)]`, placing the id first. `loadLayouts` pipes the raw `Map<Object?, Object?>` reply through `DashboardWire.decodeLayouts`, which normalizes the map to `Map<String, List<Object?>>` and coerces a null value to an empty list. The `DashboardWire` helper is intentionally thin: `encodeTiles` is an identity pass-through, reflecting that tiles are already wire-ready maps by the time they reach the channel.

Sources: [method_channel_zuraffa_dashboard.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_zuraffa_dashboard.dart#L14-L38), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L83-L91)

## Native Dispatch Semantics and Cross-Platform Parity
Both native halves dispatch on `call.method` through a `switch`/`when` and reply `notImplemented` for any unknown method. The Android plugin resolves each `saveLayout`/`removeLayout` argument list defensively, returning a `FlutterError` with code `invalid_arguments` when the id is missing or the arity is wrong; the Swift plugins enforce the same arity (`args.count == 2` / `args.count == 1`) with the identical error code and message text. The table below confirms that the wire behavior is byte-identical across the three native implementations — the only differences are cosmetic language bindings, not protocol semantics.

| Aspect | Android (Kotlin) | iOS (Swift) | macOS (Swift) |
|--------|------------------|-------------|---------------|
| Channel name | `zuraffa_dashboard` | `zuraffa_dashboard` | `zuraffa_dashboard` |
| Key prefix | `zuraffa_dashboard.` | `zuraffa_dashboard.` | `zuraffa_dashboard.` |
| Storage backend | `SharedPreferences` | `NSUserDefaults` | `NSUserDefaults` |
| Dispatch construct | `when (call.method)` | `switch call.method` | `switch call.method` |
| Unknown method | `result.notImplemented()` | `FlutterMethodNotImplementedError` | `FlutterMethodNotImplemented` |
| Bad args error code | `invalid_arguments` | `invalid_arguments` | `invalid_arguments` |
| Import module | `io.flutter.*` | `Flutter` + `UIKit` | `FlutterMacOS` |

Sources: [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L24-L93), [SwiftZuraffaDashboardPlugin.swift](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L9-L94), [SwiftZuraffaDashboardPlugin.swift](packages/zuraffa_dashboard_macos/macos/Classes/SwiftZuraffaDashboardPlugin.swift#L8-L96)

## Persistence Encoding and Opaque Storage
On the native side the tile list is never interpreted — it is serialized to a JSON string and stored under a single prefixed key per dashboard id. Android builds a `JSONArray` from the incoming list and calls `array.toString()`; the Swift plugins validate with `JSONSerialization.isValidJSONObject([tiles])` and persist the UTF-8 encoded data, returning `invalid_json` if encoding fails. On read, both sides parse the stored string back into a generic JSON value (`JSONTokener` on Android, `JSONSerialization.jsonObject` on Apple) and return it inside the layouts map. This is the mechanism that makes the contract forward-compatible: **unknown or extra fields ride through untouched** because neither native backend ever validates the tile's internal shape.

Sources: [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L38-L69), [SwiftZuraffaDashboardPlugin.swift](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L41-L73), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L23-L27)

## Error Propagation and Forward Compatibility
Errors flow back to Dart as `PlatformException` and propagate untouched through the client driver — the wire layer performs no wrapping or reinterpretation. The test suite confirms this: a mock handler that throws `PlatformException(code: 'storage_full')` surfaces with the same code on `removeLayout`. Forward compatibility is enforced at the decode boundary in the adapter, not the wire: `_decodeTiles` iterates the wire list, skips any entry that is not a `Map`, and swallows decode failures per tile so a single unknown shape from a newer native SDK degrades away rather than crashing the host. Because the platform codec yields maps with `Object?` keys while the generated `fromJson` casts to `Map<String, dynamic>`, the adapter recursively re-keys maps via `_deepStringKeys` before decoding — a wire-format detail that would otherwise break typed reconstruction.

Sources: [platform_interface_test.dart](packages/zuraffa_dashboard_platform_interface/test/platform_interface_test.dart#L101-L134), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L47-L74)

## Registration: Fixing the Channel at Runtime
The channel name is fixed at compile time, but the *active backend* is chosen at registration. Each federated `registerWith()` sets `ZuraffaDashboardPlatform.instance = MethodChannelZuraffaDashboard()` and installs `MethodChannelDashboardAdapter` as the platform `DashboardPort` factory. Before any platform package registers, the interface falls back to `DefaultZuraffaDashboardPlatform`, which answers `loadLayouts` with an empty map and makes every write a no-op — guaranteeing that pure-Dart hosts and tests never crash on an unregistered channel. The `PlatformInterface` token guard ensures only verified implementations can replace the default instance.

Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L8-L12), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L19-L72), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L28-L46)

## Where to Go Next
Having established the wire contract, continue into the interface contract that decodes it in a forward-compatible way — [Platform Interface Contract and Forward-Compatible Decoding](21-platform-interface-contract-and-forward-compatible-decoding) — then examine the concrete backend implementations in [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults). For the domain-side serialization that produces the wire tiles, see [Immutable State Management: copyWith, Patch, and JSON Serialization](11-immutable-state-management-copywith-patch-and-json-serialization).