The dashboard lifecycle is the **bookkeeping spine** of the package: four use cases that provision a board, enumerate and fetch boards, and persist a board through both persistence faces. Everything else in the domain — tile mutation and template reset — operates on the board these four create and retrieve. This page dissects `CreateDashboardUseCase`, `ListDashboardsUseCase`, `GetDashboardUseCase`, and `SaveDashboardUseCase`: their contracts, their validation and duplicate-detection strategy, their query semantics, and the consistency guarantees (and gaps) of the save path. The treatment assumes familiarity with the [Dual Persistence Model](13-dual-persistence-model-dashboardrepository-and-dashboardport) and the [Zorphy Entities](10-zorphy-entities-dashboard-dashboardtile-and-tileplacement); tile-level and reset behavior are covered on their own pages and only referenced here at the boundaries.

Sources: [spec.md](specs/001-v6-dashboard-migration/spec.md#L69-L72)

## Position in the Architecture

The four lifecycle use cases sit in the domain layer, one level below the `DashboardService` facade and one level above the `DashboardRepository` and `DashboardPort` contracts. The facade is a thin translation layer: it constructs parameter objects, invokes a use case, and returns its value. No lifecycle rule lives in the facade itself, which is why the same rules hold whether a host calls the service or resolves a use case directly from GetIt.

```mermaid
flowchart TD
    Host["Host app"] --> Service["DashboardService<br/>(facade, FR-004)"]
    Service --> Create["CreateDashboardUseCase"]
    Service --> List["ListDashboardsUseCase"]
    Service --> Get["GetDashboardUseCase"]
    Service --> Save["SaveDashboardUseCase"]
    Create --> Repo["DashboardRepository<br/>(FR-002)"]
    List --> Repo
    Get --> Repo
    Save --> Repo
    Save --> Port["DashboardPort<br/>(FR-005)"]
    Repo --> DS["DashboardDataSource"]
    DS --> Store["InMemoryDashboardStore"]
    Port --> Adapter["InMemoryDashboardAdapter<br/>or native adapter"]
```

Note the asymmetry in the wiring: three of the four lifecycle use cases depend on the repository alone, while `SaveDashboardUseCase` is the only one that also holds a `DashboardPort`. That single extra dependency is what makes save the **dual-face** operation described below. The constructor of the service makes this visible — `_save = SaveDashboardUseCase(repository, port)` while `_create`, `_list`, and `_get` receive only the repository.

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L18-L40), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L66-L80)

## The Shared Use Case Contract

Every lifecycle use case extends Zuraffa's abstract `UseCase<T, Params>` and overrides a single protected method, `execute(Params params, CancelToken? cancelToken)`. The base class wraps `execute` in a `call` method that returns a `Result<T, AppFailure>`, dispatches lifecycle hooks, and converts thrown exceptions into typed failures. The dashboard use cases follow a uniform internal discipline: **parameter object in, cancellation checkpoint first, domain logic second**. Each declares a sibling `…Params` class holding the inputs, which keeps the public surface immutable and self-documenting.

```mermaid
classDiagram
    class UseCase {
        <<abstract>>
        +call(params, cancelToken) Result
        +execute(params, cancelToken) T
    }
    class CreateDashboardUseCase {
        -DashboardRepository _repository
        +execute(CreateDashboardParams, CancelToken) Dashboard
    }
    class ListDashboardsUseCase {
        -DashboardRepository _repository
        +execute(ListDashboardsParams, CancelToken) List~Dashboard~
    }
    class GetDashboardUseCase {
        -DashboardRepository _repository
        +execute(GetDashboardParams, CancelToken) Dashboard
    }
    class SaveDashboardUseCase {
        -DashboardRepository _repository
        -DashboardPort _port
        +execute(SaveDashboardParams, CancelToken) void
    }
    UseCase <|-- CreateDashboardUseCase
    UseCase <|-- ListDashboardsUseCase
    UseCase <|-- GetDashboardUseCase
    UseCase <|-- SaveDashboardUseCase
```

One architecturally significant detail distinguishes this package from the textbook Zuraffa idiom: `DashboardService` invokes `execute(...)` **directly** rather than `call(...)`. The consequence is that typed exceptions — `DashboardNotFoundException`, `DuplicateDashboardException`, and plain `ArgumentError` — propagate to the caller instead of being folded into a `Result`. The tests confirm this contract by asserting `throwsA(isA<DuplicateDashboardException>())` and `throwsArgumentError` rather than inspecting a failure result. The trade-off is deliberate: hosts get a lean, exception-based API through the facade, while the `Result`-based `call` path with hooks remains available to anyone who resolves the use cases from the container.

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L23-L33), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L59), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L34-L65)

## Use Case Inventory

The four lifecycle use cases divide cleanly into **two commands** (create, save) and **two queries** (list, get) — a CQS split that mirrors the repository contract, which exposes `get`, `getList`, `create`, and `update` as its four operations.

| Use case | Input params | Returns | Collaborators | Primary failure modes |
| --- | --- | --- | --- | --- |
| `CreateDashboardUseCase` | `id`, `title`, `owner` | `Dashboard` (empty, non-default) | repository | `ArgumentError` on empty field; `DuplicateDashboardException` on taken id |
| `ListDashboardsUseCase` | `owner` | `List<Dashboard>` | repository | none typed; unknown owner yields `[]` |
| `GetDashboardUseCase` | `id` | `Dashboard` | repository | `DashboardNotFoundException` |
| `SaveDashboardUseCase` | `dashboard` | `void` | repository **and** port | whatever `update` / `saveLayout` raise; no wrapping |

Sources: [dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/domain/repositories/dashboard_repository.dart#L7-L14), [save_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/save_dashboard_usecase.dart#L17-L31)

## Create: Provisioning an Empty Board

`CreateDashboardUseCase` is the only lifecycle command that **validates input and probes for conflicts before writing**. Its `execute` runs three gates in strict order. First, the cancellation checkpoint. Second, a non-empty check on each of `id`, `title`, and `owner`, each raising `ArgumentError.value` naming the offending field. Third, duplicate detection: the use case performs a `repository.get` for the id and treats `DashboardNotFoundException` as the "id is free" signal, throwing `DuplicateDashboardException` if the get succeeds. Only then does it persist a fresh entity with `tiles: const []` and `isDefault: false`.

```mermaid
sequenceDiagram
    participant Host
    participant Svc as DashboardService
    participant UC as CreateDashboardUseCase
    participant Repo as DashboardRepository
    participant Store as InMemoryDashboardStore

    Host->>Svc: create(id, title, owner)
    Svc->>UC: execute(CreateDashboardParams, null)
    UC->>UC: cancelToken?.throwIfCancelled()
    UC->>UC: id / title / owner non-empty?
    Note over UC: empty field -> ArgumentError
    UC->>Repo: get({id: params.id})
    Repo-->>UC: DashboardNotFoundException (id is free)
    UC->>Repo: create(Dashboard(id, title, owner, [], false))
    Repo->>Store: dashboards[id] = dashboard
    Store-->>Repo: persisted dashboard
    Repo-->>UC: dashboard
    UC-->>Svc: dashboard
    Svc-->>Host: dashboard
```

The duplicate probe is an instance of **exception-as-control-flow**: the "not found" error is the expected branch, caught and swallowed, while a successful read is the failure condition. This is safe here because the probe and the create are two repository calls with no transaction between them, so the check is *advisory* rather than atomic. The design compensates with a second line of defense at the storage layer: the in-memory datasource's `create` independently throws `DuplicateDashboardException` if the id is already present. A backing store with a unique constraint would provide the same guarantee; the use case's probe exists to fail fast and with a domain-typed error rather than a storage-level one.

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L28-L57), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L72-L79)

The `isDefault: false` flag on creation is not incidental — it is the discriminator the reset logic later relies on to distinguish a user board from the owner's template. A created board can never be mistaken for a template, which is asserted directly in the tests (`expect(board.isDefault, isFalse, reason: 'created boards are not defaults')`). The reset machinery that consumes this flag is documented in [Default Template Restoration and Reset Logic](18-default-template-restoration-and-reset-logic).

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L50-L56), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L22-L32)

## List and Get: The Query Face

The two query use cases are the thinnest in the package — each is a cancellation checkpoint followed by a single repository call with a parameter map. `ListDashboardsUseCase` forwards `{'owner': params.owner}` as a `ListQueryParams`, and `GetDashboardUseCase` forwards `{'id': params.id}` as a `QueryParams`. Neither transforms the result; the query semantics live entirely in the datasource. The in-memory implementation filters by exact owner equality and throws `DashboardNotFoundException` for an unknown id, which is precisely the behavior the use case tests pin down: an owner with no boards receives an empty list, while an unknown id raises the typed error.

| Query | Parameter map key | Datasource behavior (in-memory) | Unknown input result |
| --- | --- | --- | --- |
| `list` | `owner` | `where((d) => d.owner == owner)` | `[]` for a non-matching owner |
| `get` | `id` | map lookup by id | `DashboardNotFoundException` |

Sources: [list_dashboards_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/list_dashboards_usecase.dart#L21-L30), [get_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/get_dashboard_usecase.dart#L21-L30), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L50-L64)

There is one subtlety worth internalizing before building on `list`: the use case performs **no validation of `owner`**, and the in-memory datasource treats a missing or empty owner as "no filter" — `if (owner is! String || owner.isEmpty) return all;`. An empty-string owner therefore returns *every* stored board rather than an empty list. The documented contract ("an unknown owner yields an empty list") holds for any non-empty owner string that matches nothing; it does not extend to the empty string. Hosts that treat owner as a security or tenancy boundary should validate it before calling, or supply a backing datasource that rejects empty owners. The same `InMemoryStoreOps.require` helper that guards `get`'s `id` parameter is *not* applied to `list`'s owner, which is the root of the asymmetry.

Sources: [list_dashboards_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/list_dashboards_usecase.dart#L13-L30), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L31-L38), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L58-L64)

## Save: Dual-Face Persistence

`SaveDashboardUseCase` is the lifecycle's **commit point** and the only one that writes to both persistence faces. Its `execute` is two awaits in a fixed order: first `_repository.update(params.dashboard)`, then `_port.saveLayout(params.dashboard.id, params.dashboard.tiles)`. The repository receives the whole entity — id, title, owner, tiles, and the `isDefault` flag — while the port receives only the tile list keyed by dashboard id. This reflects the division of labor established in the [Dual Persistence Model](13-dual-persistence-model-dashboardrepository-and-dashboardport): the repository is the authoritative domain state, and the port is a layout mirror that native adapters project into platform preferences.

```mermaid
flowchart TD
    A["SaveDashboardParams(dashboard)"] --> B["cancelToken?.throwIfCancelled()"]
    B --> C["repository.update(dashboard)<br/>domain state: full entity"]
    C --> D["port.saveLayout(id, tiles)<br/>layout mirror: tiles only"]
    D --> E["done (void)"]
    C -.->|"update throws"| X["error propagates<br/>port never written"]
    D -.->|"saveLayout throws"| Y["error propagates<br/>repository already committed"]
```

The ordering is a deliberate **authoritative-first** policy, but it is not a transaction: there is no rollback or compensation if the port write fails after the repository has committed. A host that needs atomicity across both faces must either tolerate a stale layout mirror (recoverable by calling save again) or wrap the call in its own retry. The tests verify the happy path on both faces simultaneously — after `save`, `repository.get` shows the tile and `port.loadLayouts()` shows the same tile under the dashboard id — which is the observable contract the example app relies on when it persists a board after a mutation.

Sources: [save_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/save_dashboard_usecase.dart#L23-L31), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L9-L23), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L346-L385)

A second nuance: `save` performs a bare `update` with no existence check. The in-memory datasource's `update` is an upsert (`store.dashboards[dashboard.id] = dashboard`), so saving a board that was never created will silently insert it. The lifecycle therefore permits `save` to act as an implicit create at the storage level, even though `CreateDashboardUseCase` remains the validated path. Hosts should treat `create` as the only sanctioned way to introduce a new id and reserve `save` for boards that already exist.

Sources: [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L66-L70), [data_dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/data/repositories/data_dashboard_repository.dart#L25-L26)

## The End-to-End Lifecycle Flow

Composed, the four use cases describe the full ownership arc of a board: it is **created** once, **listed** and **got** repeatedly, and **saved** after every mutation. The acceptance test in the suite exercises exactly this arc across two service lifetimes over one shared store — a simulation of an app restart — proving that a board created, mutated, and saved in "boot 1" is fully restored by `get` and `list` in "boot 2".

```mermaid
flowchart LR
    A["create<br/>(validated, empty)"] --> B["get / list<br/>(queries)"]
    B --> C["tile mutations<br/>(see page 17)"]
    C --> D["save<br/>(dual-face commit)"]
    D --> B
    B --> E["reset<br/>(see page 18)"]
    E --> D
```

The example app's `bootstrap` function shows the idiomatic first-run composition: attempt `get`, catch `DashboardNotFoundException`, `create` the board, seed tiles from the port's persisted layouts (falling back to a hardcoded template), and `save` the assembled board. This is the canonical demonstration that the lifecycle use cases are designed to be **composed by the host**, not orchestrated by the package — the package supplies the four verbs and the host writes the sentence.

Sources: [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L386-L435), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L83-L105)

## Error and Cancellation Behavior

Because the facade calls `execute` directly, the lifecycle's error surface is the typed exception taxonomy rather than a `Result`. The table below enumerates what each operation raises and what the tests assert; the full taxonomy is catalogued in [Typed Error Taxonomy and Exception Handling](19-typed-error-taxonomy-and-exception-handling).

| Operation | Condition | Raised | Test evidence |
| --- | --- | --- | --- |
| create | empty `id` / `title` / `owner` | `ArgumentError.value` | `throwsArgumentError` |
| create | id already present | `DuplicateDashboardException` | `throwsA(isA<DuplicateDashboardException>())` |
| get | unknown id | `DashboardNotFoundException` | `throwsA(isA<DashboardNotFoundException>())` |
| list | unknown owner | nothing — empty list | `expect(theirs, isEmpty)` |
| save | repository or port failure | propagates unwrapped | (no failure-path test) |

Cancellation is uniformly honored at the entry of every `execute` via `cancelToken?.throwIfCancelled()`, but the `DashboardService` facade always passes `null`, so in practice cancellation is only reachable by callers who bypass the facade and invoke the use cases directly with a token. The mechanics of tokens and typed failures are covered in [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens).

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L8-L41), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L59), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L34-L124)

## Testing the Lifecycle

The lifecycle use cases are covered by one dedicated test group each in `usecases_test.dart`, all running against a fresh `DataDashboardRepository` over an `InMemoryDashboardStore` — no platform required. The tests are written as **behavioral contracts**: they assert the returned entity, the persisted side effect, and the typed failure for every documented error path. The table maps each group to its assertions.

| Test group | Core assertions |
| --- | --- |
| `create dashboard (FR-003)` | board returned and persisted; `isDefault` false; duplicate id typed; three empty-field rejections |
| `list dashboards (FR-003)` | only the owner's boards return; unknown owner yields empty list |
| `get dashboard (FR-003)` | stored board returned; unknown id raises typed not-found |
| `save dashboard (FR-003)` | repository holds the board **and** port holds the layout with the tile intact |
| `acceptance: host journey` | create → add → move → save in boot 1; get/list restore in boot 2 |

Sources: [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L9-L124), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L346-L385), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L386-L435)

## Where to Go Next

With the lifecycle understood, the natural progression is into the operations that mutate a board between saves. Continue to [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize) for the four tile-level commands, then to [Default Template Restoration and Reset Logic](18-default-template-restoration-and-reset-logic) for the reset path that consumes the `isDefault` flag set at creation. For the complete error catalogue behind the table above, see [Typed Error Taxonomy and Exception Handling](19-typed-error-taxonomy-and-exception-handling); for how the use cases are constructed and injected, return to [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration).