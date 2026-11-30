The dashboard stack resolves into a single GetIt container through one function call, yet the persistence backend it binds is decided by a three-tier fallback chain that no host code ever touches. This page documents that seam: how `registerDashboardDependencies` composes thirteen lazy singletons, how a module-level factory variable lets a federated platform package silently upgrade the default `DashboardPort` from in-memory to native, and why the laziness of the registration is load-bearing rather than incidental. The scope is the composition root and the platform-registration handshake only — the port contract itself and the wire protocol are covered in [Platform Interface Contract and Forward-Compatible Decoding](21-platform-interface-contract-and-forward-compatible-decoding) and [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification).

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L55), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L1-L20)

## The Composition Root and Its Resolution Order

Everything the package exposes is assembled in `registerDashboardDependencies`, a free function that takes a `GetIt` instance plus three optional overrides. The container is not a global inside the package — the host owns it, and the package re-exports `GetIt` from `zuraffa` so a host needs exactly one import to both obtain the type and register against it. That single-import property is a stated requirement (FR-004) and is verified by the public API contract, which lists `registerDashboardDependencies`, `setPlatformDashboardPortFactory`, and the `GetIt` re-export as the entire DI surface.

Sources: [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L22-L33), [public-api.md](specs/001-v6-dashboard-migration/contracts/public-api.md#L18-L21)

The registration body is a single cascade of `registerLazySingleton` calls. Every binding is lazy, meaning no constructor runs at registration time; each is instantiated on first resolution. This matters because the platform factory is read inside the `DashboardPort` factory closure, so the decision about which backend to use is deferred to the moment a consumer first asks for the port — not the moment the app registered its dependencies.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L56-L64)

The dependency graph that the cascade encodes is shallow and strictly layered. `DashboardPort` and `DashboardDataSource` are leaves; `DashboardRepository` depends on the data source; nine use cases depend on the repository, with `SaveDashboardUseCase` and `ResetDashboardUseCase` additionally depending on the port; `DashboardService` depends on the port and the repository, and internally constructs its own use case instances rather than resolving them from the container.

```mermaid
graph TD
    subgraph Overrides["Optional host overrides"]
        P["port: DashboardPort?"]
        R["repository: DashboardRepository?"]
        DS["dataSource: DashboardDataSource?"]
    end
    subgraph Defaults["Default factories"]
        DP["DashboardPort<br/>_defaultDashboardPort()"]
        DSD["DashboardDataSource<br/>InMemoryDashboardDataSource(InMemoryDashboardStore())"]
        DR["DashboardRepository<br/>DataDashboardRepository(dataSource)"]
    end
    UC["9 Use Cases<br/>(Save + Reset also take port)"]
    SVC["DashboardService<br/>(constructs own use cases)"]
    P --> DP
    DS --> DSD
    DSD --> DR
    R --> DR
    DP --> UC
    DR --> UC
    DP --> SVC
    DR --> SVC
    UC -.->|not resolved from container| SVC
```

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L105), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L19-L40)

Note the asymmetry in the diagram: the use cases are registered and resolvable, but `DashboardService` does not consume those registrations. It receives only `port` and `repository` and instantiates its own use case objects in its initializer list. The container registrations therefore serve two distinct audiences — hosts that want to invoke a single use case directly, and the acceptance test that asserts all nine resolve — while the facade remains a self-contained unit whose behavior is fully determined by the two injected collaborators.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L65-L104), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L343-L352)

## The Three-Tier Port Fallback

The single most consequential line in the composition root is the port binding, because its factory delegates to `_defaultDashboardPort()`, which encodes a three-tier precedence. An explicit `port:` argument wins outright. Absent that, a registered platform factory is invoked. Absent both, a fresh `InMemoryDashboardAdapter` is constructed. The `??` chain is evaluated inside the lazy closure, so the tiers are consulted at first resolution.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L29-L57)

| Tier | Source | When it applies | Resulting backend |
|---|---|---|---|
| 1 | `port:` parameter | Host explicitly injects | Whatever the host supplies, registered verbatim |
| 2 | `_platformDashboardPortFactory` | A federated package called `setPlatformDashboardPortFactory` | `MethodChannelDashboardAdapter` over native preferences |
| 3 | Hardcoded fallback | Pure-Dart host, tests, no platform package | `InMemoryDashboardAdapter`, process-lifetime state |

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L37-L41), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L9)

Tier 3 is what satisfies FR-005: the package remains pure Dart with no `flutter` dependency, and the entire dashboard layer runs and tests without a platform. Tier 1 is what makes the stack testable with a substitute backend — the test suite asserts that an injected port is registered by identity (`identical(port, customPort)`), not merely that it is of the right type.

Sources: [spec.md](specs/001-v6-dashboard-migration/spec.md#L77-L79), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L363-L371)

## Platform Factory Registration Mechanics

`setPlatformDashboardPortFactory` writes to a top-level mutable `DashboardPort? Function()?`. This is deliberately module-level global state rather than a container binding, and the reason is bootstrap ordering: the platform package's `registerWith()` runs before `main()` executes, so it cannot possibly register into a container the host has not yet created. A global variable is the only channel available at that point in the lifecycle. The setter accepts `null`, which is the documented reset path and is used by the test suite to restore the pure-Dart default after exercising tier 2.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L35), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L373-L383)

Each federated package's Dart entrypoint performs exactly two assignments inside `registerWith()`. First it installs the MethodChannel client as the platform interface singleton, which routes all channel traffic to the native Kotlin or Swift plugin. Second it installs the port factory, which is the assignment that changes dashboard persistence behavior. The two are separate concerns: the first configures *how* to talk to native code, the second configures *that* the dashboard layer should use it.

Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L8-L13), [zuraffa_dashboard_ios.dart](packages/zuraffa_dashboard_ios/lib/zuraffa_dashboard_ios.dart#L8-L13), [zuraffa_dashboard_macos.dart](packages/zuraffa_dashboard_macos/lib/zuraffa_dashboard_macos.dart#L8-L13)

Flutter discovers these entrypoints through the `dartPluginClass` field in each package's `pubspec.yaml` under `flutter.plugin.platforms.<platform>`. All three platforms declare the same native `pluginClass` (`ZuraffaDashboardPlugin`) and differ only in the Dart class name, which is what makes the registration symmetric across the federated family.

Sources: [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L13-L20), [pubspec.yaml](packages/zuraffa_dashboard_ios/pubspec.yaml#L14-L18), [pubspec.yaml](packages/zuraffa_dashboard_macos/pubspec.yaml#L14-L18)

```mermaid
sequenceDiagram
    participant App as Flutter App
    participant Plat as Platform Package
    participant PI as ZuraffaDashboardPlatform
    participant DI as dashboard_di.dart
    participant GetIt
    App->>Plat: registerWith() (dartPluginClass)
    Plat->>PI: instance = MethodChannelZuraffaDashboard()
    Plat->>DI: setPlatformDashboardPortFactory(MethodChannelDashboardAdapter)
    App->>DI: registerDashboardDependencies(getIt)
    Note over DI,GetIt: 13 lazy singletons, nothing constructed
    App->>GetIt: getIt<DashboardService>()
    GetIt->>DI: resolve DashboardPort (first time)
    DI->>DI: _platformDashboardPortFactory?.call()
    DI-->>GetIt: MethodChannelDashboardAdapter
    GetIt-->>App: DashboardService (native-backed)
```

The platform interface singleton setter is guarded by `PlatformInterface.verifyToken`, so a third-party package cannot hijack the channel implementation without extending the sealed interface. The port factory has no equivalent guard — it is a plain function pointer — which is a deliberate trade: the factory only selects a `DashboardPort` implementation, and the security boundary that matters sits one layer down at the token check.

Sources: [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L13-L30), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L31-L35)

## Bridging Native to Port

`MethodChannelDashboardAdapter` is the object the tier-2 factory produces. It implements the core package's `DashboardPort` and forwards each method to a `ZuraffaDashboardPlatform` instance, defaulting to `ZuraffaDashboardPlatform.instance` when none is injected. This adapter lives in the platform interface package, not the core package, which is what keeps the core free of any Flutter dependency while still allowing native persistence to satisfy the same port contract that the in-memory default does.

Sources: [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L5-L24), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L3-L9)

Because the adapter is a `DashboardPort`, the substitution is invisible above the port boundary. `SaveDashboardUseCase` and `ResetDashboardUseCase` call `saveLayout` on whatever port they were constructed with, so the same use case code writes to process memory in a test and to `SharedPreferences` or `NSUserDefaults` on device. The example app demonstrates the host-visible consequence: `main()` calls `registerDashboardDependencies(getIt)` with no arguments, and the comment on its bootstrap function records that the layouts it reads arrive through the native adapter on device.

Sources: [save_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/save_dashboard_usecase.dart#L17-L31), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L17-L42), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L72-L84)

## Registration Patterns and Test Isolation

Three registration idioms appear across the codebase, each suited to a different context. The production host uses the global `GetIt.instance` and no overrides. Tests use `GetIt.asNewInstance()` to obtain an isolated container, which prevents cross-test binding bleed. The acceptance test goes further and injects a `repository:` built over a shared `InMemoryDashboardStore`, so two separate service lifetimes — simulating an app restart — read and write the same underlying state.

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L6-L6), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L386-L397), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L11-L14)

| Context | Container | Overrides | Backend exercised |
|---|---|---|---|
| Example app / production | `GetIt.instance` | none | Platform adapter if registered, else in-memory |
| Widget test of documented journey | `GetIt.asNewInstance()` | none | In-memory |
| DI unit tests | `GetIt.asNewInstance()` | `port:`, `repository:`, or factory | All three tiers asserted |
| Restart acceptance test | `GetIt.asNewInstance()` per boot | `repository:` over shared store | In-memory store persistence |

Sources: [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L332-L397), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L9-L14)

One hazard follows directly from the global nature of the factory: because `_platformDashboardPortFactory` is module-level state, a test that sets it must clear it, or subsequent tests in the same process silently resolve tier 2 instead of tier 3. The suite handles this by calling `setPlatformDashboardPortFactory(null)` in the same test body that sets it, rather than relying on a teardown block. Any new test touching the factory should follow the same paired-set-and-reset discipline.

Sources: [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L373-L383), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L33-L35)

## Where to Go Next

The port and repository contracts that this composition root wires are examined in depth in [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport), and the concrete in-memory implementations that tiers 1 and 3 resolve to are catalogued in [In-Memory Datasources, Stores, and Adapters](14-in-memory-datasources-stores-and-adapters). For the native side of the handshake, continue to [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults). The nine use cases that the container registers are documented individually in [Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases) and [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize).