The `zuraffa_dashboard` core package is engineered to run **without a platform**. Before any native plugin is loaded, every read and write flows through pure-Dart, process-lifetime state. This page dissects that default substrate: the in-memory **datasource** that stores dashboard metadata, the in-memory **store** that backs it, and the in-memory **adapter** that persists tile layouts. Understanding these three components is the key to seeing how the same dependency-injection seam that serves tests also serves production persistence — the in-memory implementations are simply the fallback that a federated platform package replaces.

Sources: [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L7-L21), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L8)

## Two Parallel In-Memory Tracks

The dashboard layer separates **what a dashboard is** from **how its tiles are laid out**, and each concern has its own in-memory implementation. The **datasource track** (FR-002) manages `Dashboard` metadata — identity, title, owner — through a repository over a `DashboardDataSource`. The **port track** (FR-005) manages the per-dashboard `List<DashboardTile>` layouts through a `DashboardPort`. Both default to in-memory state, but they are deliberately decoupled so that a platform can override one, the other, or both.

```mermaid
graph TD
    subgraph Metadata["Datasource Track — FR-002"]
        Repo["DataDashboardRepository"]
        DS["DashboardDataSource (abstract)"]
        Store["InMemoryDashboardStore\nMap&lt;String, Dashboard&gt;"]
        IMDS["InMemoryDashboardDataSource"]
        Repo --> DS
        DS -.implemented by.-> IMDS
        IMDS --> Store
    end
    subgraph Layouts["Port Track — FR-005"]
        Port["DashboardPort (abstract)"]
        Adapter["InMemoryDashboardAdapter\nMap&lt;String, List&lt;DashboardTile&gt;&gt;"]
        Port -.implemented by.-> Adapter
    end
    DI["registerDashboardDependencies"] -.wires defaults.-> Repo
    DI -.wires default.-> Port
```

The two tracks never share state directly. A `Dashboard`'s tiles and the layout persisted through the `DashboardPort` are reconciled higher up, in the save/reset use cases — a boundary this page does not cross. What matters here is that each track is independently replaceable at the same DI seam.

Sources: [dashboard_datasource.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard/dashboard_datasource.dart#L5-L13), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L3-L23), [data_dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/data/repositories/data_dashboard_repository.dart#L7-L27)

## The Datasource Contract and Its Store

The `DashboardDataSource` is an abstract contract mixed with Zuraffa's `Loggable` and `FailureHandler`, declaring four operations — `get`, `getList`, `create`, and `update` — parameterized by Zuraffa's `QueryParams<Dashboard>` and `ListQueryParams<Dashboard>`. This mirrors the sibling generated datasources in the wider Zuraffa ecosystem, so a backed implementation can be dropped in without reshaping the domain. Behind the contract sits the **`InMemoryDashboardStore`**, a thin wrapper over a single `Map<String, Dashboard> dashboards` field whose only behavior is `clear()`, intended for resetting state between tests.

The store is intentionally anemic: it holds no logic. All query interpretation lives in the datasource, and all shared error/validation helpers live in a sibling `InMemoryStoreOps` class. `InMemoryStoreOps.require` extracts and validates a required string query parameter, throwing an `invalid_query` platform exception when it is missing, while `InMemoryStoreOps.notFound` builds a `not_found` exception. These helpers keep the datasource methods terse and consistent with the generated-datasource idiom.

Sources: [dashboard_datasource.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard/dashboard_datasource.dart#L7-L13), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L14-L39)

## InMemoryDashboardDataSource: CRUD Semantics

`InMemoryDashboardDataSource` implements the contract by reading and writing through the shared store. Its behavior is precise and worth tabulating, because each method has distinct guard semantics that the test suite pins down. `create` rejects a duplicate id with `DuplicateDashboardException`, whereas `update` performs an unconditional upsert. `get` raises `DashboardNotFoundException` for an unknown id, and `getList` treats a missing or empty `owner` parameter as "return everything" rather than an error.

| Method | Required param | Behavior | Failure mode |
| --- | --- | --- | --- |
| `get` | `id` (string) | Returns the stored dashboard | `invalid_query` if id missing; `DashboardNotFoundException` if absent |
| `getList` | none (`owner` optional) | Returns all, or filters by `owner` when a non-empty string is given | Never throws on missing owner |
| `create` | — | Stores under `dashboard.id` | `DuplicateDashboardException` if id already present |
| `update` | — | Unconditional upsert under `dashboard.id` | None |

The class mixes in `Loggable` and `FailureHandler` exactly as the abstract contract does, preserving the cross-cutting behavior expected of a Zuraffa datasource. Because every method is `async`, the in-memory implementation is substitutable for a networked or disk-backed one without callers awaiting differently.

Sources: [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L43-L80), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L200-L271)

## The Port Contract and InMemoryDashboardAdapter

On the layout side, the `DashboardPort` is the technology-agnostic contract that consumers program against. It declares four operations over tile layouts: `loadLayouts` returns a map keyed by dashboard id, `saveLayout` persists a tile list for one id, `removeLayout` deletes one id's layout, and `removeAll` clears everything. The contract's documentation is explicit that absent ids are simply missing from the returned map — an empty map means nothing was persisted, never an error.

`InMemoryDashboardAdapter` is the pure-Dart implementation, backed by a private `Map<String, List<DashboardTile>> _layouts`. Its defining trait is **defensive immutability**: `saveLayout` stores an `List.unmodifiable` copy of the incoming tiles, and `loadLayouts` rebuilds the result map with `List.unmodifiable` copies of every stored list. This guarantees that a caller mutating the list it passed in — or the list it received back — cannot corrupt the adapter's internal state, a property that a native bridge cannot enforce as cheaply.

```mermaid
classDiagram
    class DashboardPort {
        <<abstract>>
        +loadLayouts() Map
        +saveLayout(id, tiles) void
        +removeLayout(id) void
        +removeAll() void
    }
    class InMemoryDashboardAdapter {
        -Map _layouts
        +loadLayouts() Map
        +saveLayout(id, tiles) void
        +removeLayout(id) void
        +removeAll() void
    }
    class MethodChannelDashboardAdapter {
        +ZuraffaDashboardPlatform platform
        +loadLayouts() Map
        +saveLayout(id, tiles) void
    }
    DashboardPort <|.. InMemoryDashboardAdapter
    DashboardPort <|.. MethodChannelDashboardAdapter
```

The `removeLayout` operation is a deliberate no-op for absent ids, and `removeAll` simply clears the map — semantics the tests confirm by removing a missing id and asserting the surviving layouts are untouched.

Sources: [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L9-L23), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L8-L33), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L305-L329)

## Comparing the Two Tracks

Although both tracks are "in-memory," they differ in state shape, mutation guards, and the failure surface they expose. The table below anchors the distinction so the two are never conflated.

| Dimension | Datasource Track | Port Track |
| --- | --- | --- |
| Contract | `DashboardDataSource` | `DashboardPort` |
| In-memory type | `InMemoryDashboardDataSource` | `InMemoryDashboardAdapter` |
| State holder | `InMemoryDashboardStore` (`Map<String, Dashboard>`) | private `_layouts` (`Map<String, List<DashboardTile>>`) |
| Shared state | Yes — store is injected and shareable | No — each adapter owns its map |
| Reset hook | `store.clear()` | `removeAll()` |
| Error surface | Typed not-found / duplicate / invalid-query | None — absent ids are silent |
| Immutability | Entity-level (immutable `Dashboard`) | List-level defensive copies |

The datasource track exposes a rich typed error surface because metadata operations must signal missing or conflicting records; the port track is intentionally silent because a missing layout is a normal, recoverable state. This asymmetry is by design and is why the two are modeled as separate contracts rather than one.

Sources: [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L14-L39), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L11-L32), [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L7-L41)

## How the In-Memory Defaults Are Wired

The in-memory components are not manually instantiated by consumers; they are the **defaults** installed by `registerDashboardDependencies`. When no `DashboardPort` is injected and no platform factory has registered, the container resolves `InMemoryDashboardAdapter`. When no `DashboardDataSource` is injected, it resolves `InMemoryDashboardDataSource(InMemoryDashboardStore())` — a fresh store created per registration. The `DataDashboardRepository` then wraps that datasource, so the entire metadata stack is in-memory by default with zero configuration.

```dart
// The defaults, distilled from registerDashboardDependencies:
getIt
  ..registerLazySingleton<DashboardPort>(() => port ?? _defaultDashboardPort())
  ..registerLazySingleton<DashboardDataSource>(
    () => dataSource ?? InMemoryDashboardDataSource(InMemoryDashboardStore()),
  )
  ..registerLazySingleton<DashboardRepository>(
    () => repository ?? DataDashboardRepository(getIt<DashboardDataSource>()),
  );
```

The DI test asserts this contract directly: after registering with no arguments, `getIt<DashboardPort>()` is an `InMemoryDashboardAdapter`, and a full service journey (create → persist) completes end to end. The full registration surface, including all nine use cases, is covered in [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration).

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L64), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L332-L360)

## Swapping In-Memory for Platform Persistence

The in-memory defaults are a **fallback, not a lock-in**. A federated platform package installs a real `DashboardPort` at registration time by calling `setPlatformDashboardPortFactory`, which the container's `_defaultDashboardPort` consults before falling back to `InMemoryDashboardAdapter`. The platform interface package supplies `MethodChannelDashboardAdapter`, which implements the same `DashboardPort` by bridging onto the native `ZuraffaDashboardPlatform` — and, notably, decodes wire tiles defensively, skipping unknown shapes rather than crashing, a forward-compatibility posture the in-memory adapter does not need.

```mermaid
sequenceDiagram
    participant App
    participant DI as registerDashboardDependencies
    participant Factory as _platformDashboardPortFactory
    participant Port as DashboardPort
    App->>DI: register (no port injected)
    DI->>Factory: _defaultDashboardPort()
    alt platform package registered
        Factory-->>DI: MethodChannelDashboardAdapter()
    else no platform package
        Factory-->>DI: InMemoryDashboardAdapter()
    end
    DI-->>Port: registered as singleton
```

The Android entrypoint demonstrates the pattern: its `registerWith()` sets the platform instance and calls `setPlatformDashboardPortFactory(() => MethodChannelDashboardAdapter())`, so any app depending on the platform package transparently upgrades from in-memory to on-device persistence. The native bridge and wire format are detailed in [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults).

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L29-L41), [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L8-L13), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L18-L59)

## Why In-Memory Exists: The Testing Seam

The in-memory components are the reason the entire dashboard layer tests without a platform. Test fixtures construct a fresh `InMemoryDashboardStore` per call — `DataDashboardRepository(InMemoryDashboardDataSource(InMemoryDashboardStore()))` — giving each test an isolated, deterministic store. The port tests instantiate `InMemoryDashboardAdapter` directly to verify save/load round-trips, absent-id tolerance, and `removeAll`. Because the same DI seam that yields these fakes in tests yields real adapters in production, the tests exercise the identical wiring path the app uses. The broader fake-and-mutation strategy is covered in [Test Strategy, In-Memory Fakes, and Mutation Testing](23-test-strategy-in-memory-fakes-and-mutation-testing).

Sources: [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L9-L11), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L274-L329)

## Where to Go Next

With the in-memory substrate understood, the natural progression is to see how the container assembles these defaults alongside the use cases in [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration), how the dual persistence model frames the repository/port split in [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport), and how the native side ultimately replaces the in-memory adapter in [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults).