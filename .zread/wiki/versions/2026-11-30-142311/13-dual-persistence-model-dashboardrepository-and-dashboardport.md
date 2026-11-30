The zuraffa_dashboard core package deliberately splits persistence into **two complementary contracts** that answer two different questions. `DashboardRepository` answers *"what is the authoritative domain state of a board?"* — the full `Dashboard` entity with its id, title, owner, default flag, and tiles. `DashboardPort` answers *"where is the on-device layout snapshot that native code should mirror?"* — a technology-agnostic map of tile lists keyed by dashboard id. Understanding why both exist, and how a single mutation writes through both, is the key to reasoning about the whole data layer. This page dissects each contract, the bridge that unites them, and the dependency-injection seam that selects a real platform adapter or the pure-Dart default.

Sources: [dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/domain/repositories/dashboard_repository.dart#L1-L14), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L1-L23)

## Two Contracts, Two Responsibilities
The architecture is best understood as a relationship between a **domain-facing repository** and a **platform-facing port**. The repository is expressed in the vocabulary of the domain — `Dashboard` entities and Zuraffa `QueryParams` — and mirrors the sibling generated repositories so the codebase stays uniform. The port is expressed in the vocabulary of persistence primitives — `loadLayouts`, `saveLayout`, `removeLayout`, `removeAll` — and carries only the tile layout, never the surrounding entity metadata. The diagram below shows how a use case sits above both, how each contract is implemented, and where the platform boundary falls.

```mermaid
graph TD
    UC["Use Cases<br/>(Save / Reset)"] --> REPO["DashboardRepository<br/>(domain contract, FR-002)"]
    UC --> PORT["DashboardPort<br/>(layout contract, FR-005)"]

    REPO --> DDR["DataDashboardRepository"]
    DDR --> DS["DashboardDataSource"]
    DS --> STORE["InMemoryDashboardStore<br/>(full Dashboard entities)"]

    PORT --> IMA["InMemoryDashboardAdapter<br/>(pure-Dart default)"]
    PORT --> MCA["MethodChannelDashboardAdapter<br/>(platform bridge)"]
    MCA --> NATIVE["ZuraffaDashboardPlatform<br/>(native SharedPreferences / NSUserDefaults)"]

    classDef domain fill:#e3f2fd,stroke:#1565c0,color:#0d47a1;
    classDef platform fill:#fff3e0,stroke:#e65100,color:#bf360c;
    class REPO,PORT domain;
    class MCA,NATIVE platform;
```

The repository path is pure Dart and always available; the port path is the seam where a federated platform package plugs in real on-device storage. The two are intentionally decoupled so the entire dashboard layer — and every host app's business logic — runs and tests without any platform present.

Sources: [data_dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/data/repositories/data_dashboard_repository.dart#L7-L27), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L33), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L41)

## Contract Comparison
Although both are abstract classes living in the domain layer, they differ sharply in surface area, data shape, and default implementation. The table below calibrates the mental model before diving into each.

| Dimension | DashboardRepository (FR-002) | DashboardPort (FR-005) |
|---|---|---|
| Question answered | Authoritative domain state | On-device layout snapshot |
| Data carried | Full `Dashboard` entity | `Map<String, List<DashboardTile>>` |
| Operations | `get`, `getList`, `create`, `update` | `loadLayouts`, `saveLayout`, `removeLayout`, `removeAll` |
| Query style | Zuraffa `QueryParams` / `ListQueryParams` | Plain dashboard-id keys |
| Default implementation | `DataDashboardRepository` over `InMemoryDashboardDataSource` | `InMemoryDashboardAdapter` |
| Platform replaceable? | No (swap the datasource instead) | Yes (federated platform factory) |
| Consumer | CRUD use cases | Save/Reset use cases + diagnostics |

The repository is the broader, entity-centric contract; the port is the narrow, layout-centric one. Neither is a subtype of the other — they are siblings that meet only inside specific use cases.

Sources: [dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/domain/repositories/dashboard_repository.dart#L7-L14), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L9-L23)

## DashboardRepository: The Domain State Face
`DashboardRepository` is the domain's view of dashboard persistence, intentionally shaped to mirror the sibling generated repositories so the codebase reads uniformly. It exposes four operations: `get` for a single board by query, `getList` for many, `create` for a new board, and `update` to persist a mutated board after a tile add, remove, move, or resize. Crucially, the contract mentions nothing about *how* state is stored — that is delegated entirely to the data layer.

The concrete `DataDashboardRepository` is a thin pass-through: it holds a `DashboardDataSource` and forwards every call verbatim. This indirection is the classic repository pattern payoff — you can swap datasources (in-memory for tests, backed for production) without ever touching the domain or the use cases. The default datasource, `InMemoryDashboardDataSource`, reads and writes full `Dashboard` entities through a shared `InMemoryDashboardStore`, throwing typed errors such as `DashboardNotFoundException` and `DuplicateDashboardException` on the edges.

Sources: [data_dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/data/repositories/data_dashboard_repository.dart#L9-L27), [dashboard_datasource.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard/dashboard_datasource.dart#L5-L13), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L41-L80)

## DashboardPort: The Layout Snapshot Face
`DashboardPort` is the technology-agnostic contract that consumers program against while platform adapters implement. Its surface is deliberately minimal and layout-only: `loadLayouts` returns every persisted layout keyed by dashboard id (absent ids are simply missing, an empty map means nothing persisted); `saveLayout` overwrites a single board's tiles atomically; `removeLayout` deletes one board's layout as a no-op when absent; and `removeAll` clears everything. There is no notion of title, owner, or default flag here — the port traffics purely in `DashboardTile` lists.

The pure-Dart `InMemoryDashboardAdapter` is the default implementation, an in-memory state machine backed by a `Map<String, List<DashboardTile>>` that stores unmodifiable tile lists so callers cannot mutate persisted state by reference. This default is what makes the whole package testable without a platform. When a federated platform package registers, it replaces this default with a `MethodChannelDashboardAdapter` that bridges the port onto the native `ZuraffaDashboardPlatform`, serializing tiles through their generated `toJson` and decoding unknown wire shapes defensively so a newer native SDK never crashes the host.

Sources: [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L9-L23), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L8-L33), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L18-L59)

## The Bridge: Dual Writes in the Use Cases
The two contracts are not redundant — they are deliberately written together by the use cases that mutate a board's persisted form. `SaveDashboardUseCase` is the clearest example: it takes both a `DashboardRepository` and a `DashboardPort`, and its `execute` performs a **dual write** — first `_repository.update(...)` to persist the authoritative domain state, then `_port.saveLayout(...)` to mirror the layout snapshot to the platform. `ResetDashboardUseCase` follows the same shape: it reads boards through the repository, restores tiles from the owner's default template, updates the repository, and then mirrors the restored layout through the port.

This ordering matters. The repository write is the source of truth; the port write is the platform-facing mirror. The sequence below traces a single `save` call from the facade down through both persistence faces.

```mermaid
sequenceDiagram
    participant Host
    participant Service as DashboardService
    participant UC as SaveDashboardUseCase
    participant Repo as DashboardRepository
    participant Port as DashboardPort

    Host->>Service: save(dashboard)
    Service->>UC: execute(SaveDashboardParams)
    UC->>Repo: update(dashboard)
    Repo-->>UC: Dashboard (domain state)
    UC->>Port: saveLayout(id, tiles)
    Port-->>UC: void (layout mirrored)
    UC-->>Service: void
```

Note that the CRUD-oriented use cases (create, list, get, add, remove, move, resize) depend on the repository *only*; only save and reset touch both faces. This keeps the port writes concentrated exactly where a full persisted snapshot must be re-mirrored.

Sources: [save_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/save_dashboard_usecase.dart#L14-L32), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L14-L44), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L18-L59)

## Wiring and Platform Selection
`registerDashboardDependencies` is the single composition root that binds both contracts into the GetIt container. The `DashboardPort` registration resolves to a caller-supplied `port` if present, otherwise `_defaultDashboardPort()`, which returns the platform package's real adapter if a factory was registered via `setPlatformDashboardPortFactory`, and otherwise falls back to a fresh `InMemoryDashboardAdapter`. The `DashboardRepository` registration resolves to a caller-supplied repository or a `DataDashboardRepository` wrapping the default in-memory datasource. Both are then injected into the use cases and the `DashboardService` facade.

This gives three clean deployment modes from one wiring function: pure-Dart tests (no factory, in-memory everything), a custom injected port, or a real device (a federated package calls `setPlatformDashboardPortFactory` from its `registerWith()` at app start). The `DashboardService.layouts()` method exposes the port's mirrored layouts for diagnostics, making the second persistence face observable at runtime.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L29-L105), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L101-L102), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L55-L72)

## Where to Go Next
The repository's default datasource and store are examined in depth in [In-Memory Datasources, Stores, and Adapters](14-in-memory-datasources-stores-and-adapters). The registration seam and platform-factory mechanism are covered fully in [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration). To see how the port's wire format crosses the MethodChannel, continue to [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification), and for the use cases that perform the dual write, see [Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases).