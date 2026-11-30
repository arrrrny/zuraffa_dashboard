This page dissects the native half of the zuraffa_dashboard federated plugin stack — the Kotlin `ZuraffaDashboardPlugin` that persists to Android **SharedPreferences** and the Swift `ZuraffaDashboardPlugin` that persists to Apple **NSUserDefaults** on both iOS and macOS. The scope is deliberately narrow: how each native class registers itself with the Flutter engine, how it dispatches the four channel methods (`loadLayouts`, `saveLayout`, `removeLayout`, `removeAll`), how it serializes opaque JSON payloads into a key-value store under a shared `zuraffa_dashboard.` prefix, and how it resolves each call exactly once. The Dart-side routing that feeds these plugins is covered in [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification) and [Platform Interface Contract and Forward-Compatible Decoding](21-platform-interface-contract-and-forward-compatible-decoding); this page assumes that contract as a prerequisite.

## Architectural Position: The Native Leaf of the Federated Stack

Each native plugin is the terminal consumer of a single `MethodChannel` named `zuraffa_dashboard`. The Dart entrypoint (`registerWith()`) installs a `MethodChannelZuraffaDashboard` as the platform instance and registers a `MethodChannelDashboardAdapter` as the `DashboardPort` factory; the native class then services the four wire methods that the channel driver invokes. The diagram below traces a `saveLayout` call from the Dart seam down to the platform key-value store, showing where each of the three implementations diverges only in storage backend.

```mermaid
flowchart TD
    App["App code / DashboardService"] --> Adapter["MethodChannelDashboardAdapter (Dart)"]
    Adapter --> Driver["MethodChannelZuraffaDashboard (Dart)"]
    Driver -->|"invokeMethod('saveLayout', [id, tiles])"| Channel["MethodChannel: zuraffa_dashboard"]
    Channel --> Android["ZuraffaDashboardPlugin.kt (Kotlin)"]
    Channel --> Swift["ZuraffaDashboardPlugin.swift (iOS/macOS)"]
    Android -->|"putString + apply()"| SP["SharedPreferences: zuraffa_dashboard"]
    Swift -->|"set + synchronize via UserDefaults"| UD["NSUserDefaults.standard"]
```

The three `registerWith()` functions are byte-for-byte identical in intent — each sets `ZuraffaDashboardPlatform.instance` and calls `setPlatformDashboardPortFactory`, differing only in the class name (`ZuraffaDashboardAndroid`, `ZuraffaDashboardIOS`, `ZuraffaDashboardMacos`). This uniformity is what allows a single Dart caller to remain platform-agnostic while the native leaf swaps storage engines.
Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L8-L13), [zuraffa_dashboard_ios.dart](packages/zuraffa_dashboard_ios/lib/zuraffa_dashboard_ios.dart#L8-L13), [zuraffa_dashboard_macos.dart](packages/zuraffa_dashboard_macos/lib/zuraffa_dashboard_macos.dart#L8-L13)

## The Shared Namespacing Contract

All three implementations partition the key-value store by prefixing every dashboard id with the literal `zuraffa_dashboard.`. This is the single most important cross-platform invariant: it lets `removeAll` sweep only this plugin's entries without touching unrelated app data, and it lets `loadLayouts` reconstruct the id set by stripping the prefix. The prefix constant is declared once per native class — `PREFIX` in Kotlin, `prefix` in Swift — and the SharedPreferences *file* itself is separately named `zuraffa_dashboard` (distinct from the per-key prefix).

| Concern | Android | iOS / macOS |
|---|---|---|
| Store | `SharedPreferences` file `"zuraffa_dashboard"` | `UserDefaults.standard` |
| Per-key prefix | `"zuraffa_dashboard."` | `"zuraffa_dashboard."` |
| Key format | `PREFIX + id` | `prefix + id` |
| Value type | single `String` (JSON) | single `String` (JSON) |
| `removeAll` strategy | iterate `preferences.all.keys`, remove prefixed | iterate `dictionaryRepresentation().keys`, remove prefixed |

Because the stored value is always an opaque JSON string, the native side never interprets tile structure — it treats the payload as a black box, satisfying the forward-compatibility rule that unknown fields survive a round-trip untouched.
Sources: [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L24-L34), [SwiftZuraffaDashboardPlugin.swift (iOS)](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L9-L24), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L24-L27)

## Android: The Kotlin SharedPreferences Plugin

The Kotlin class implements both `FlutterPlugin` (engine lifecycle) and `MethodCallHandler` (call dispatch). Attachment is where storage is acquired: `onAttachedToEngine` builds the `MethodChannel` from the binary messenger, installs itself as the handler, and opens the SharedPreferences file in `MODE_PRIVATE`. Detachment nulls the handler, preventing orphaned callbacks after engine teardown. The dispatch block is a `when` over `call.method` that resolves each branch exactly once — either `result.success(...)` or `result.error(...)` — with a `notImplemented()` fallback that mirrors the Swift `FlutterMethodNotImplementedError`.

The most instructive divergence from the Apple side is JSON handling. Android wraps the incoming tiles list in a `JSONArray` (promoting a single non-list value to a one-element array), then persists `array.toString()`. On read, it decodes each stored string with `JSONTokener(payload).nextValue()` inside a `runCatching` block, so a corrupt entry is silently skipped rather than aborting the whole load. Writes use the asynchronous `edit().apply()` path, which the contract permits because the result is resolved immediately after enqueuing the mutation.
Sources: [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L20-L48), [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L50-L98)

```mermaid
flowchart LR
    A["onAttachedToEngine"] --> B["open SharedPreferences(MODE_PRIVATE)"]
    B --> C{"onMethodCall"}
    C -->|loadLayouts| D["iterate all, filter prefix, JSONTokener"]
    C -->|saveLayout| E["JSONArray(tiles).toString → putString.apply"]
    C -->|removeLayout| F["edit.remove.apply"]
    C -->|removeAll| G["sweep prefixed keys, apply"]
    C -->|else| H["notImplemented"]
```

## Apple: The Swift NSUserDefaults Plugin (iOS and macOS)

The iOS and macOS Swift classes are near-identical twins — the only material differences are `import Flutter` vs `import FlutterMacOS`, `registrar.messenger()` vs `registrar.messenger`, and `FlutterMethodNotImplementedError` vs `FlutterMethodNotImplemented`. Both hold a `UserDefaults` reference (defaulting to `.standard`) and expose an `init(defaults:)` seam that accepts an injected instance — a deliberate testability affordance absent from the Kotlin class, which reaches directly for `applicationContext`.

The Swift `saveLayout` performs stricter validation than its Kotlin counterpart: it guards that arguments are a two-element array with a `String` head (else `invalid_arguments`), then verifies `JSONSerialization.isValidJSONObject([tiles])` before encoding (else `invalid_json`). This produces typed `FlutterError`s rather than the Kotlin side's simpler null-check errors. On read, `loadLayouts` reduces over `dictionaryRepresentation()`, filtering by prefix, casting each value to `String`, decoding UTF-8 to `Data`, and parsing via `JSONSerialization.jsonObject` — any failure at any step causes that entry to be skipped via the `guard ... else { return }` chain. This mirrors Android's `runCatching` skip-on-corruption semantics using Swift's optional-binding idiom.
Sources: [SwiftZuraffaDashboardPlugin.swift (iOS)](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L9-L50), [SwiftZuraffaDashboardPlugin.swift (iOS)](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L52-L95), [SwiftZuraffaDashboardPlugin.swift (macOS)](packages/zuraffa_dashboard_macos/macos/Classes/SwiftZuraffaDashboardPlugin.swift#L8-L52)

## Method-by-Method Behavioral Comparison

The table below contrasts how each backend satisfies the four contract methods, highlighting where the implementations are semantically equivalent and where they diverge in validation strictness and error typing.

| Method | Android (Kotlin) | Apple (Swift) | Contract guarantee |
|---|---|---|---|
| `loadLayouts` | `HashMap` from `preferences.all`, `JSONTokener` per entry, `runCatching` skips bad rows | `reduce` over `dictionaryRepresentation()`, `JSONSerialization`, `guard`-skip bad rows | Returns `dashboardId → tile-list`; missing key = never saved |
| `saveLayout` | null-check id/tiles → `invalid_arguments`; wrap in `JSONArray`; `putString.apply` | 2-element + String guard → `invalid_arguments`; `isValidJSONObject` guard → `invalid_json`; `set` | Overwrites atomically; error on failure |
| `removeLayout` | null-check id → `invalid_arguments`; `edit.remove.apply` | 1-element + String guard → `invalid_arguments`; `removeObject` | No-op when absent |
| `removeAll` | iterate `all.keys`, remove prefixed, single `apply` | iterate `dictionaryRepresentation().keys`, `removeObject` each | Removes every layout |
| unknown method | `result.notImplemented()` | `FlutterMethodNotImplemented(Error)` | Must resolve exactly once |

The Android side collapses both invalid-arguments and invalid-JSON conditions into a single `invalid_arguments` error, whereas Swift distinguishes `invalid_arguments` from `invalid_json`. Neither divergence violates the contract, which mandates only that each call resolve exactly once with success or a `PlatformException`/`FlutterError`.
Sources: [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L36-L93), [SwiftZuraffaDashboardPlugin.swift (iOS)](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L26-L94), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L12-L22)

## Packaging and Engine Wiring

Each native plugin is declared in its package's `pubspec.yaml` under `flutter.plugin`, binding a `pluginClass` (the native entrypoint the engine instantiates) to a `dartPluginClass` (the Dart `registerWith()` target). Android additionally names the Kotlin `package`. The native build files set the toolchain floors: Android uses AGP 8.7.3, Kotlin 2.1.0, `compileSdk 35`, `minSdk 23`, JVM target 17; the iOS podspec targets iOS 13.0 / Swift 5.9, and the macOS podspec targets macOS 10.15 / Swift 5.9, each depending on `Flutter`/`FlutterMacOS` respectively.

| Package | pluginClass | dartPluginClass | Native toolchain |
|---|---|---|---|
| `zuraffa_dashboard_android` | `ZuraffaDashboardPlugin` (pkg `com.zuraffa.dashboard`) | `ZuraffaDashboardAndroid` | AGP 8.7.3, Kotlin 2.1.0, minSdk 23, JVM 17 |
| `zuraffa_dashboard_ios` | `ZuraffaDashboardPlugin` | `ZuraffaDashboardIOS` | iOS 13.0, Swift 5.9, `Flutter` |
| `zuraffa_dashboard_macos` | `ZuraffaDashboardPlugin` | `ZuraffaDashboardMacos` | macOS 10.15, Swift 5.9, `FlutterMacOS` |

The Android manifest is intentionally empty (a single self-closing `<manifest>`), confirming the plugin requires no special permissions — SharedPreferences needs none. This keeps the integration surface minimal and avoids permission bloat in host apps.
Sources: [pubspec.yaml (android)](packages/zuraffa_dashboard_android/pubspec.yaml#L12-L19), [pubspec.yaml (ios)](packages/zuraffa_dashboard_ios/pubspec.yaml#L12-L18), [build.gradle](packages/zuraffa_dashboard_android/android/build.gradle#L4-L46), [zuraffa_dashboard_ios.podspec](packages/zuraffa_dashboard_ios/ios/zuraffa_dashboard_ios.podspec#L4-L17), [zuraffa_dashboard_macos.podspec](packages/zuraffa_dashboard_macos/macos/zuraffa_dashboard_macos.podspec#L4-L17), [AndroidManifest.xml](packages/zuraffa_dashboard_android/android/src/main/AndroidManifest.xml#L1-L2)

## Design Rationale: Why Opaque Strings and a Shared Prefix

Two decisions recur across all three implementations and are worth isolating as architectural principles. First, **payload opacity**: every backend persists the tile list as a single JSON string without inspecting fields, which is the mechanism that delivers forward compatibility — a newer native SDK writing richer tile shapes round-trips safely because the older native side never decodes into typed structs. Second, **prefix-scoped sweeping**: `removeAll` never calls a blanket `clear()`/`removeAll`; it enumerates keys and removes only those bearing the `zuraffa_dashboard.` prefix, guaranteeing the plugin cannot clobber sibling data sharing the same store. Together these choices make the native layer a dumb, safe persistence adapter rather than a schema-aware one — the schema authority lives entirely in the Dart core package's generated `toJson`/`fromJson`.
Sources: [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L13-L19), [SwiftZuraffaDashboardPlugin.swift (iOS)](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L4-L8), [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L19-L27)

## Where to Go Next

Having traced how the native leaves persist opaque JSON into SharedPreferences and NSUserDefaults, continue to [Test Strategy, In-Memory Fakes, and Mutation Testing](23-test-strategy-in-memory-fakes-and-mutation-testing) to see how these native paths are exercised without a device, or return to [Platform Interface Contract and Forward-Compatible Decoding](21-platform-interface-contract-and-forward-compatible-decoding) to revisit the Dart codec that these plugins serve. For the release mechanics that ship these three native packages together, proceed to [Automated Multi-Package Publishing Pipeline](25-automated-multi-package-publishing-pipeline).