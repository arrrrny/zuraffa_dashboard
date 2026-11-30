The `zuraffa_dashboard_platform_interface` package is the **federated contract layer** that stands between the pure-Dart core and the native Kotlin/Swift plugins. It defines a single abstract platform contract, a safe no-op default, a MethodChannel driver, and — most critically — a decoding bridge engineered so that a newer native SDK writing richer tile shapes can never crash an older host application. This page dissects that contract surface and the forward-compatible decoding strategy that makes the wire format evolvable without breaking deployed apps.

## The Layered Contract Architecture

The package is deliberately layered so each concern — the abstract contract, the wire codec, the channel transport, and the port bridge — is independently testable and independently replaceable. The `plugin_platform_interface` token mechanism enforces that only the legitimate federated platform packages can register themselves as the active implementation, preventing third-party code from silently hijacking the persistence stack. Every layer speaks the same four-method vocabulary (`loadLayouts`, `saveLayout`, `removeLayout`, `removeAll`), so the contract is uniform from the abstract base down to the raw MethodChannel invocation.

```mermaid
graph TD
    Core["Core Package<br/>DashboardPort (pure Dart)"]
    Adapter["MethodChannelDashboardAdapter<br/>forward-compatible decoder"]
    Platform["ZuraffaDashboardPlatform<br/>abstract contract + token"]
    Default["DefaultZuraffaDashboardPlatform<br/>safe no-op fallback"]
    Channel["MethodChannelZuraffaDashboard<br/>channel driver"]
    Native["Native Kotlin / Swift plugins"]

    Core -.->|implements| Adapter
    Adapter -->|delegates to| Platform
    Platform -.->|default instance| Default
    Channel -->|extends| Platform
    Channel -->|MethodChannel 'zuraffa_dashboard'| Native
    Native -->|registerWith sets instance| Platform
```

The abstract base class `ZuraffaDashboardPlatform` extends `PlatformInterface` with a private token, and its static `instance` setter calls `PlatformInterface.verifyToken` before assignment — a guard that rejects any implementation not constructed with the shared token. The four abstract methods throw `UnimplementedError` by default, forcing concrete subclasses to declare intent explicitly rather than inheriting silent behavior. Sources: [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L13-L53)

The `DefaultZuraffaDashboardPlatform` is the safety net: it returns an empty map from `loadLayouts` and no-ops every write. This is not merely a convenience — it is the mechanism that lets the entire core package, and any pure-Dart host or test, depend on the interface **before** any native platform package has registered. The composed stack answers every call safely, never crashing, which the adapter test verifies explicitly by constructing an adapter with no platform package present. Sources: [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L59-L72), [adapter_test.dart](packages/zuraffa_dashboard_platform_interface/test/adapter_test.dart#L80-L92)

## The Wire Codec: DashboardWire

`DashboardWire` is an `abstract final class` — a namespace, not an instantiable type — that centralizes the two pure functions governing wire shape: `decodeLayouts` and `encodeTiles`. Layouts travel as JSON maps of the shape `{dashboardId: [tile, …]}`, where each tile is the output of its generated `toJson`. The decoder is defensively tolerant: it casts the payload to `Map<Object?, Object?>?`, coalesces a null to a const empty map, and normalizes each value to a `List<Object?>` via `.toList()`. This means a malformed or partial payload degrades to "nothing persisted" rather than throwing. Sources: [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L80-L92)

| Helper | Input | Output | Tolerance Behavior |
|--------|-------|--------|--------------------|
| `decodeLayouts` | `Object?` (raw channel payload) | `Map<String, List<Object?>>` | null → empty map; null list → empty list |
| `encodeTiles` | `List<Object?>` | `List<Object?>` | identity passthrough (tiles already JSON maps) |
| `channelName` | — | `'zuraffa_dashboard'` | single shared channel constant |

The `encodeTiles` function is intentionally an identity operation — the tiles arriving at the channel driver are already JSON-encoded maps produced by the adapter's `tile.toJson()` call, so the codec simply forwards them. This keeps the encode path free of transformation surprises and preserves any extra fields the native side may have written. Sources: [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L91-L91)

## MethodChannel Transport and Registration

`MethodChannelZuraffaDashboard` is the client half of the wire — the class the native Kotlin/Swift plugins effectively implement. It holds a single `static const MethodChannel('zuraffa_dashboard')` so the channel name is identical across every platform package. Each override maps directly to one documented method: `loadLayouts` invokes with no arguments and pipes the raw result through `DashboardWire.decodeLayouts`; `saveLayout` sends `[dashboardId, encodeTiles(tiles)]` as a positional list; `removeLayout` sends `[dashboardId]`; and `removeAll` sends nothing. Because the driver does not catch `PlatformException`, a native storage failure propagates untouched to the caller. Sources: [method_channel_zuraffa_dashboard.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_zuraffa_dashboard.dart#L9-L39)

Registration is symmetric across all three federated packages. Each `registerWith()` performs exactly two assignments: it sets `ZuraffaDashboardPlatform.instance = MethodChannelZuraffaDashboard()` (routing the abstract contract to the channel driver) and calls `setPlatformDashboardPortFactory(() => MethodChannelDashboardAdapter())` (routing the core's `DashboardPort` to the bridging adapter). This dual registration is what makes on-device persistence the default the moment a platform package loads, while leaving the package pure-Dart and testable until then. Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L1-L12), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L29-L41)

## Forward-Compatible Decoding: The Core Discipline

The heart of this page is `MethodChannelDashboardAdapter._decodeTiles`, the routine that guarantees a newer native SDK writing richer or unfamiliar tile shapes degrades gracefully rather than crashing the host. It iterates the raw tile list, skips any entry that is not a `Map`, and wraps each `DashboardTile.fromJson` call in a `try … on Object` that swallows decode failures. The result is a list containing only the well-formed tiles — unknown shapes silently vanish, the good ones survive. The adapter test proves this by injecting one valid wire tile beside a `{'completely': 'unknown'}` tile and asserting exactly one survives. Sources: [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L47-L59), [adapter_test.dart](packages/zuraffa_dashboard_platform_interface/test/adapter_test.dart#L24-L60)

A second forward-compatibility hazard is the **key-type mismatch** between the platform codec and the generated `fromJson`. The MethodChannel decodes JSON maps with `Object?` keys, but the generated `_$DashboardTileFromJson` casts to `Map<String, dynamic>`. The adapter bridges this with `_deepStringKeys` and `_deepValue`, which recursively convert every map key to `String` and recurse into nested maps and lists. Without this normalization, a legitimately-shaped tile would fail the cast and be wrongly discarded as "unknown." Sources: [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L61-L74), [dashboard_tile.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.g.dart#L9-L23)

```mermaid
flowchart TD
    A["Raw wire tile (Object?)"] --> B{"is Map?"}
    B -- No --> X["Skip (degrade)"]
    B -- Yes --> C["_deepStringKeys<br/>recurse maps + lists"]
    C --> D["DashboardTile.fromJson"]
    D -- Success --> E["Typed tile kept"]
    D -- Throws Object --> X
    E --> F["List of well-formed tiles"]
    X --> F
```

The encode path is the mirror image and equally forward-preserving: `saveLayout` maps each typed `DashboardTile` through `tile.toJson()`, so any extra fields the native layer previously stored are not stripped by the Dart side — they ride back untouched. The contract spec codifies this as a rule: *"Unknown/extra fields forward untouched (forward compatibility)."* Sources: [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L32-L38), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L24-L27)

## Contract Summary and Evolution Guarantees

The following table consolidates the four-method contract, its argument shapes, and the forward-compatibility guarantee that applies at each boundary. Together these guarantees mean the wire format can evolve — new tile types, new config fields, richer placement metadata — without a coordinated lockstep release across the native and Dart layers.

| Method | Arguments | Result | Forward-Compat Guarantee |
|--------|-----------|--------|--------------------------|
| `loadLayouts` | none | `Map<String, List<Object?>>` | null-safe decode; unknown tiles skipped, not fatal |
| `saveLayout` | `[String id, List<Map> tiles]` | `void` | typed tiles encoded via `toJson`; extra fields preserved |
| `removeLayout` | `[String id]` | `void` (no-op absent) | `PlatformException` propagates untouched |
| `removeAll` | none | `void` | no-op safe on default instance |

The design philosophy is consistent throughout: **the native side treats stored shapes as opaque**, persisting the JSON map exactly as received, while the Dart side treats decode failures as a signal to degrade rather than crash. This asymmetry is intentional — the platform is the source of truth for storage, and the host application must remain resilient against a future richer payload. Sources: [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L12-L30), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L74-L92)

## Where to Go Next

Having established the platform contract and its forward-compatible decoding discipline, the natural progression is to see how the native side honors this contract in practice — continue to [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults) for the Kotlin and Swift storage internals. For the transport-level detail that precedes this page, revisit [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification). To understand how the adapter plugs into the broader dependency-injection seam, see [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration), and for the typed-error behavior that governs the non-decode failure paths, consult [Typed Error Taxonomy and Exception Handling](19-typed-error-taxonomy-and-exception-handling).