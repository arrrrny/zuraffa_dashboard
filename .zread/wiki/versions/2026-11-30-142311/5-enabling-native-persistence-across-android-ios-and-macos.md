Out of the box, the `zuraffa_dashboard` core package is **pure Dart** and keeps dashboard layouts in memory — perfect for tests, but lost the moment an app restarts. Turning on real, on-device persistence is a matter of adding the right federated platform package to your app and letting Flutter auto-register it. This page walks you through that integration end to end: what each package installs, how the native MethodChannel is wired to the core `DashboardPort`, and how to confirm your layouts now survive an app relaunch. It is the practical companion to the deeper protocol and native-implementation references in the Deep Dive section.

Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L1-L13) [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L41)

## The Persistence Model at a Glance
Native persistence in this ecosystem is a **federated plugin** concern layered beneath a single, stable contract. The core package never talks to `SharedPreferences` or `NSUserDefaults` directly; instead it depends on an abstract `DashboardPort`. A platform package supplies a concrete implementation that crosses a `MethodChannel` into native code, where the layout JSON is written to the OS key-value store. The diagram below shows the four packages and the direction of dependency, from your app down to the device store.

```mermaid
graph TD
    App["Your Flutter App"] --> Core["zuraffa_dashboard (core, pure Dart)"]
    App --> Android["zuraffa_dashboard_android"]
    App --> IOS["zuraffa_dashboard_ios"]
    App --> Macos["zuraffa_dashboard_macos"]
    Android --> PI["zuraffa_dashboard_platform_interface"]
    IOS --> PI
    Macos --> PI
    PI --> Core
    Core -->|DashboardPort| PI
    Android -.->|MethodChannel zuraffa_dashboard| SP[("Android SharedPreferences")]
    IOS -.->|MethodChannel zuraffa_dashboard| UD[("iOS NSUserDefaults")]
    Macos -.->|MethodChannel zuraffa_dashboard| UD2[("macOS NSUserDefaults")]
```

The critical design property is that the **wire contract is identical across all three platforms**: same channel name (`zuraffa_dashboard`), same four methods, same JSON payload shape. This means you integrate once and the behavior is uniform whether your app runs on Android, iOS, or macOS.

Sources: [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L1-L17) [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L4-L13)

## What Each Platform Package Provides
Each federated package is a thin, symmetric wrapper: a Dart entrypoint class that registers the native plugin, plus the native source that does the actual reading and writing. The table below summarizes the concrete backing store and native language for each target.

| Package | Backing Store | Native Language | Dart Entrypoint | Native Plugin Class |
|---------|--------------|-----------------|-----------------|--------------------|
| `zuraffa_dashboard_android` | SharedPreferences (`zuraffa_dashboard` file, `zuraffa_dashboard.` key prefix) | Kotlin | `ZuraffaDashboardAndroid` | `ZuraffaDashboardPlugin` (`com.zuraffa.dashboard`) |
| `zuraffa_dashboard_ios` | NSUserDefaults (`zuraffa_dashboard.` key prefix) | Swift 5.9 | `ZuraffaDashboardIOS` | `ZuraffaDashboardPlugin` |
| `zuraffa_dashboard_macos` | NSUserDefaults (`zuraffa_dashboard.` key prefix) | Swift 5.9 | `ZuraffaDashboardMacos` | `ZuraffaDashboardPlugin` |

Every package declares `implements: zuraffa_dashboard` in its `pubspec.yaml` and depends on both the core package and the platform interface, which is what lets Flutter's plugin tooling discover and auto-register it. The Android plugin additionally pins `minSdk = 23` and `compileSdk = 35`, while the Apple podspecs target iOS 13.0+ and macOS 10.15+ respectively.

Sources: [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L12-L25) [build.gradle](packages/zuraffa_dashboard_android/android/build.gradle#L26-L42) [zuraffa_dashboard_ios.podspec](packages/zuraffa_dashboard_ios/ios/zuraffa_dashboard_ios.podspec#L14-L16) [zuraffa_dashboard_macos.podspec](packages/zuraffa_dashboard_macos/macos/zuraffa_dashboard_macos.podspec#L14-L16)

## How Registration Wires Persistence
The "magic" that turns on persistence is a single `registerWith()` call that Flutter invokes automatically at app startup for each detected plugin. That call does two things: it installs the native MethodChannel driver as the active platform instance, and it registers a factory that produces the `DashboardPort` bridge. The flowchart below traces the sequence from app launch to a persisted write.

```mermaid
flowchart TD
    A["App starts"] --> B{"Flutter detects plugin?"}
    B -->|yes| C["ZuraffaDashboardAndroid/IOS/Macos.registerWith()"]
    C --> D["ZuraffaDashboardPlatform.instance = MethodChannelZuraffaDashboard()"]
    C --> E["setPlatformDashboardPortFactory(MethodChannelDashboardAdapter)"]
    E --> F["registerDashboardDependencies(getIt)"]
    F --> G["_defaultDashboardPort() returns MethodChannelDashboardAdapter"]
    G --> H["DashboardService.saveDashboard -> DashboardPort.saveLayout"]
    H --> I["MethodChannel 'zuraffa_dashboard' -> native plugin"]
    I --> J["SharedPreferences / NSUserDefaults write"]
```

The key seam is `_defaultDashboardPort()`: when you call `registerDashboardDependencies(getIt)` **without** passing a `port`, it falls back to the platform factory if one registered, otherwise to `InMemoryDashboardAdapter`. This is why the same app code persists on a real device but stays hermetic in tests — no platform package registers in the test harness, so the in-memory default is used.

Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L8-L13) [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L29-L57)

## Enabling Persistence Step-by-Step
The integration is deliberately minimal. You add one dependency and change nothing else in your business logic — the DI seam picks up the real adapter automatically.

**Step 1 — Add the platform package for each target you ship.** Because these are federated plugins, you add only the packages matching your build targets.

```yaml
# pubspec.yaml (app)
dependencies:
  zuraffa_dashboard: ^7.6.1
  zuraffa_dashboard_android: ^7.6.1   # Android target
  zuraffa_dashboard_ios: ^7.6.1       # iOS target
  zuraffa_dashboard_macos: ^7.6.1     # macOS target
```

**Step 2 — Register the dashboard stack as before.** No code change is required; the platform package's `registerWith()` has already installed the factory by the time this runs.

```dart
final getIt = GetIt.instance;
registerDashboardDependencies(getIt); // port omitted -> real adapter on device
final dashboards = getIt<DashboardService>();
```

The before/after below captures the essence of the change: the app code is identical, but the resolved `DashboardPort` flips from volatile memory to durable device storage.

| Aspect | Before (no platform package) | After (platform package added) |
|--------|------------------------------|--------------------------------|
| Resolved `DashboardPort` | `InMemoryDashboardAdapter` | `MethodChannelDashboardAdapter` |
| Backing store | In-process `Map` | SharedPreferences / NSUserDefaults |
| Survives app restart | No | Yes |
| App code changes | — | None |

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L37-L57) [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L22)

## The Wire Protocol in Practice
All persistence flows through four methods on the single `zuraffa_dashboard` channel. The native side treats stored payloads as **opaque JSON** — it persists exactly what it receives and forwards unknown fields untouched, which is what makes the format forward-compatible. The table lists each method, its arguments, and its result contract.

| Method | Arguments | Result | Notes |
|--------|-----------|--------|-------|
| `loadLayouts` | none | `Map<String, List<Object?>>` (dashboardId → tiles) | Empty map means nothing persisted; a missing key means never saved |
| `saveLayout` | `[String dashboardId, List<Map> tiles]` | `void` | Overwrites atomically; errors on persistence failure |
| `removeLayout` | `[String dashboardId]` | `void` | No-op when the id is absent |
| `removeAll` | none | `void` | Clears every persisted layout |

On the Dart side, `MethodChannelZuraffaDashboard` is the client half that invokes these methods, while `MethodChannelDashboardAdapter` translates between typed `DashboardTile` objects and the wire maps. On the native side, each plugin resolves every call exactly once — either success or a `PlatformException` — and rejects malformed arguments with an `invalid_arguments` error code.

Sources: [method_channel_zuraffa_dashboard.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_zuraffa_dashboard.dart#L9-L39) [method-channel-protocol.md](specs/001-v6-dashboard-migration/contracts/method-channel-protocol.md#L12-L27) [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L36-L93)

## Forward-Compatible Decoding
A subtle but important safety property lives in the adapter's decode path. When `loadLayouts` returns, each wire tile is decoded through `DashboardTile.fromJson`, but any tile that fails to decode is **skipped rather than crashing the host**. This means a newer native SDK writing richer tile shapes will not break an older app — the unknown tiles simply degrade away while well-formed tiles continue to load. The adapter also recursively converts `Object?`-keyed maps into `String`-keyed maps, reconciling the platform codec's output with the generated `fromJson` cast.

Sources: [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L26-L74) [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L74-L92)

## Verifying It Works
The platform interface package ships tests that exercise the contract without a real device, using a mock MethodChannel handler. You can mirror this to confirm your integration decodes and encodes correctly. The most valuable test asserts two behaviors at once: that an unknown-shape wire tile degrades away while a well-formed one decodes typed, and that the composed stack answers every call safely even before any platform registers.

```dart
// Mock the native side, then assert the adapter round-trips typed tiles.
TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
    .setMockMethodCallHandler(MethodChannelZuraffaDashboard.channel, (call) async {
  if (call.method == 'loadLayouts') return {kMain: [wireTile(), {'completely': 'unknown'}]};
  return null;
});
final adapter = MethodChannelDashboardAdapter(platform: MethodChannelZuraffaDashboard());
final layouts = await adapter.loadLayouts();
expect(layouts[kMain], hasLength(1)); // unknown tile degrades, good one stays
```

Sources: [adapter_test.dart](packages/zuraffa_dashboard_platform_interface/test/adapter_test.dart#L23-L92) [platform_interface_test.dart](packages/zuraffa_dashboard_platform_interface/test/platform_interface_test.dart#L14-L30)

## Troubleshooting
| Symptom | Likely Cause | Resolution |
|---------|-------------|-----------|
| Layouts still vanish on restart | Platform package not in `pubspec.yaml` for the target | Add `zuraffa_dashboard_android`/`_ios`/`_macos` and rebuild |
| Persistence works in tests but not on device (or vice-versa) | Expected — tests use `InMemoryDashboardAdapter` | This is by design; verify on a real device/emulator |
| `invalid_arguments` `PlatformException` | Malformed call arguments reaching native | Ensure you call through `DashboardService`/`DashboardPort`, not the raw channel |
| Unknown tiles silently disappear after upgrade | Forward-compat degradation | Expected; the newer native SDK writes richer shapes than the app decodes |
| `registerWith()` never runs | Plugin not declared with `implements: zuraffa_dashboard` | Use the published federated packages rather than hand-rolling a plugin |

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L41) [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L47-L59)

## Where to Go Next
Now that persistence is enabled, deepen your understanding of the layers you just wired together. Read [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport) to see how the port coexists with the repository, then [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration) for the full DI seam. For the exact byte-level contract, continue to [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification), [Platform Interface Contract and Forward-Compatible Decoding](21-platform-interface-contract-and-forward-compatible-decoding), and [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults). To return to the broader installation path, see [Monorepo Structure and Federated Package Overview](3-monorepo-structure-and-federated-package-overview) and [Setting Up the Core Package and Running the Example App](4-setting-up-the-core-package-and-running-the-example-app).