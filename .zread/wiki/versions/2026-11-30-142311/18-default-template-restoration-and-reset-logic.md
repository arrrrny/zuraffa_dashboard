Default template restoration in `zuraffa_dashboard` implements the **reset-to-default** capability mandated by **FR-003**, enabling host applications to deterministically revert a mutated dashboard grid back to a canonical baseline layout. Rather than treating restoration as a destructive deletion of the dashboard entity, the architecture defines reset as an **owner-scoped template projection**: the target board preserves its identity (`id`, `title`, `owner`, and `isDefault` flag) while replacing its ordered tile collection with a defensive copy of the tiles belonging to the owner's designated template board (`isDefault == true`). To maintain strict consistency across the package's dual-persistence model, `ResetDashboardUseCase` atomically commits the restored domain state through `DashboardRepository` and mirrors the resulting tile layout through `DashboardPort`. Sources: [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L7-L45), [spec.md](specs/001-v6-dashboard-migration/spec.md#L61-L72)

## Architectural Context and Template Entity Semantics

In the Zuraffa v6 domain model, every `Dashboard` entity carries a boolean discriminator `isDefault` alongside its identity (`id`), display metadata (`title`), ownership scope (`owner`), and ordered tile list (`tiles`). Standard runtime dashboards instantiated via `CreateDashboardUseCase` are explicitly initialized with `isDefault: false` and an empty tile list (`const []`), establishing them as mutable working surfaces rather than templates. Conversely, a dashboard marked with `isDefault: true` functions as an immutable reference blueprint scoped to a specific `owner`. Because `Dashboard` is generated as an immutable Zorphy entity, `ResetDashboardUseCase` never mutates the template board in place; instead, it extracts the template's tile sequence and applies it to the target board via `copyWith`. Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L8-L27), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L12-L48), [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L20-L57)

The following table contrasts standard runtime dashboards against default template dashboards and outlines how `ResetDashboardUseCase` treats each role:

| Entity Role | `isDefault` Flag | Creation Pathway | Tile State at Creation | Role in `ResetDashboardUseCase` |
| :--- | :--- | :--- | :--- | :--- |
| **Runtime Dashboard** | `false` | `CreateDashboardUseCase` or direct repository insertion | Empty (`const []`) or user-populated | **Target**: receives the tile list from the owner's template (or `const []` if none exists). |
| **Default Template** | `true` | Direct repository seeding (`DashboardRepository.create`) | Predefined canonical `List<DashboardTile>` | **Source**: queried by `owner`; its `tiles` list is cloned onto the target dashboard. |
| **Owner Without Template** | N/A | No board with `isDefault: true` exists for `dashboard.owner` | N/A | **Fallback**: target dashboard's `tiles` are reset to `const []`, clearing all custom tiles. |

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L43-L56), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L387-L464), [data-model.md](specs/001-v6-dashboard-migration/data-model.md#L10-L25)

## Module Interaction and Execution Architecture

Before examining the internal mechanics of template restoration, consider the structural relationship between the service facade, the reset use case, the domain repository, and the platform port. `ResetDashboardUseCase` is unique among the nine dashboard use cases in that it consumes **both** persistence abstractions defined by the package: `DashboardRepository` (which manages full `Dashboard` domain aggregates in the datasource/store layer) and `DashboardPort` (which manages lightweight per-dashboard tile layout snapshots persisted natively or in memory).

```mermaid
graph TD
    HostApp["Host Application / Example UI"] -->|reset| Service["DashboardService.reset(dashboardId)"]
    Service -->|execute ResetDashboardParams| ResetUC["ResetDashboardUseCase"]
    ResetUC -->|1. get id| Repo["DashboardRepository"]
    ResetUC -->|2. getList owner| Repo
    Repo --> DS["InMemoryDashboardDataSource / Custom DataSource"]
    DS --> Store["InMemoryDashboardStore.dashboards"]
    ResetUC -->|3. copyWith tiles| Entity["Immutable Dashboard Entity"]
    ResetUC -->|4. update restored| Repo
    ResetUC -->|5. saveLayout id, tiles| Port["DashboardPort"]
    Port --> Adapter["InMemoryDashboardAdapter / MethodChannelDashboardAdapter"]
    Adapter -->|Native Bridge if Federated| Native["Android SharedPreferences / Apple NSUserDefaults"]
```

The interaction flow above illustrates how `ResetDashboardUseCase` bridges domain aggregate management and platform layout mirroring without coupling either layer to the other. In the dependency injection container (`registerDashboardDependencies`), `ResetDashboardUseCase` is constructed as a lazy singleton receiving the shared `DashboardRepository` and `DashboardPort` instances, while `DashboardService` instantiates its own internal `ResetDashboardUseCase` bound to the same injected `port` and `repository`. Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L18-L40), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L75-L105), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L33), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L18-L45)

## Step-by-Step Execution Pipeline of `ResetDashboardUseCase`

The `execute` method of `ResetDashboardUseCase` follows a strict five-stage sequence designed to enforce cancellation safety, owner-scoped template isolation, immutability, and dual-store synchronization.

### 1. Cancellation Check and Target Board Retrieval
Execution begins with `cancelToken?.throwIfCancelled()`, adhering to the Zuraffa `UseCase<Dashboard, ResetDashboardParams>` contract. The use case then queries `DashboardRepository.get` using `QueryParams<Dashboard>(params: {'id': params.dashboardId})`. If no dashboard matches `params.dashboardId`, the underlying datasource raises a typed `DashboardNotFoundException`, halting the reset before any template lookup or persistence write occurs. Sources: [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L23-L31), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L50-L56), [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L7-L14)

### 2. Owner-Scoped Template Discovery
Using the resolved `dashboard.owner`, the use case invokes `_repository.getList(ListQueryParams<Dashboard>(params: {'owner': dashboard.owner}))` and filters the resulting collection with `.where((b) => b.isDefault).toList()`. Scoping the template search strictly to `dashboard.owner` guarantees multi-tenant isolation: a user's reset operation can only draw from templates registered under their own `owner` scope and can never accidentally restore another tenant's layout. Sources: [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L32-L35), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L58-L64)

### 3. Immutable Reconstruction with Defensive Tile Copying
The target dashboard is reconstructed via `dashboard.copyWith(tiles: ...)`. When `templates` is non-empty, the use case assigns `List.of(templates.first.tiles)` rather than passing `templates.first.tiles` directly. In Dart, `List.of(...)` allocates a new growable list instance containing the same immutable `DashboardTile` elements, preventing any subsequent in-place list mutation on the restored dashboard from altering the in-memory `Dashboard` object held by the template board in `InMemoryDashboardStore`. When `templates.isEmpty`, the ternary expression evaluates to `const []`, resetting the board to an empty tile list. Because `copyWith` only overrides `tiles`, the target dashboard retains its original `id`, `title`, `owner`, and `isDefault` (`false`) values. Sources: [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L36-L40), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L34-L48)

### 4. Dual Persistence Commit (Repository and Port Synchronization)
After constructing `restored`, the use case persists the updated domain entity via `await _repository.update(restored)` and immediately mirrors the new tile layout to the platform abstraction via `await _port.saveLayout(updated.id, updated.tiles)`. This two-phase write ensures that both the domain store (`InMemoryDashboardStore` or a production datasource) and the platform layout store (`InMemoryDashboardAdapter` or native `SharedPreferences` / `NSUserDefaults` via `MethodChannelDashboardAdapter`) reflect the exact same canonical tile sequence, eliminating stale custom tiles from the native layout cache. Sources: [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L41-L44), [data_dashboard_repository.dart](packages/zuraffa_dashboard/lib/src/data/repositories/data_dashboard_repository.dart#L14-L27), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L9-L23)

## Template Resolution and Fallback Behavior Comparison

Template resolution in `ResetDashboardUseCase` branches on whether the target dashboard's owner has a registered `isDefault: true` board. The table below contrasts the resulting state transitions across both branches, as verified by the unit test suite in `usecases_test.dart`.

| Scenario | Owner Template State | Target Board Before Reset | Target Board After Reset (`tiles`) | `DashboardPort` Layout After Reset | Identity Fields (`id`, `title`, `owner`, `isDefault`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Standard Template Restoration** | Owner has 1 board with `isDefault: true` (`tile.default`) | Contains custom tile (`tile.sales`) | `[DashboardTile(id: 'tile.default')]` (cloned via `List.of`) | Overwritten with `[tile.default]` | Preserved unchanged (`id: 'main'`, `isDefault: false`) |
| **Template-less Owner Fallback** | Owner has 0 boards with `isDefault: true` | Newly created empty board (`id: 'solo'`, `owner: 'user-2'`) | `[]` (`const []`) | Overwritten with `[]` (empty list) | Preserved unchanged (`id: 'solo'`, `isDefault: false`) |
| **Unknown Dashboard Target** | N/A (target `dashboardId` does not exist) | N/A | N/A (throws `DashboardNotFoundException`) | Untouched (no write executed) | N/A |

Sources: [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L387-L464), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L28-L44)

A key architectural distinction surfaced during TDD Cycle 20 is that template lookup is strictly **per-owner** rather than global. If a test or application attempts to test the "no template" fallback using an owner who already owns a template board, the lookup will succeed and restore that owner's template; triggering the empty fallback requires querying a board whose `owner` has no `isDefault: true` board in the repository. Sources: [cycle-log.md](specs/001-v6-dashboard-migration/tdd/cycle-log.md#L263-L276)

## Architectural Comparison with Sibling Lifecycle Use Cases

Comparing `ResetDashboardUseCase` against `SaveDashboardUseCase` and tile-level mutation use cases (`AddTileUseCase`, `RemoveTileUseCase`, `MoveTileUseCase`, `ResizeTileUseCase`) highlights why reset requires dual dependencies (`DashboardRepository` + `DashboardPort`) whereas incremental tile mutations only require `DashboardRepository`.

| Use Case | Input Parameters | Dependencies | Mutation Strategy | Repository Write | Port Layout Write (`saveLayout`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `AddTileUseCase` | `(dashboardId, tile)` | `DashboardRepository` | Appends tile via `copyWith` | `_repository.update(updated)` | None (deferred until `save` or `reset`) |
| `RemoveTileUseCase` | `(dashboardId, tileId)` | `DashboardRepository` | Filters out tile via `copyWith` | `_repository.update(updated)` | None (deferred until `save` or `reset`) |
| `MoveTileUseCase` | `(dashboardId, tileId, row, column)` | `DashboardRepository` | Replaces tile placement via `copyWith` | `_repository.update(updated)` | None (deferred until `save` or `reset`) |
| `ResizeTileUseCase` | `(dashboardId, tileId, rowSpan, colSpan)` | `DashboardRepository` | Replaces tile spans via `copyWith` | `_repository.update(updated)` | None (deferred until `save` or `reset`) |
| `SaveDashboardUseCase` | `(dashboard)` | `DashboardRepository`, `DashboardPort` | Persists full snapshot | `_repository.update(params.dashboard)` | `_port.saveLayout(id, tiles)` |
| `ResetDashboardUseCase` | `(dashboardId)` | `DashboardRepository`, `DashboardPort` | Restores owner's `isDefault` tiles or `[]` | `_repository.update(restored)` | `_port.saveLayout(updated.id, updated.tiles)` |

Sources: [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L16-L42), [save_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/save_dashboard_usecase.dart#L14-L32), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L14-L45)

By writing through `_port.saveLayout` directly at the conclusion of `ResetDashboardUseCase`, the system guarantees that even if a host application previously bypassed `SaveDashboardUseCase` (for instance, during initial bootstrap seeding), invoking `reset` immediately overwrites any stale or partial native layout entry with the exact canonical tile list.

## Integration in `DashboardService` and Host Applications

In `DashboardService`, the reset journey is exposed as a first-class facade method `Future<Dashboard> reset(String dashboardId)` that delegates to `_reset.execute(ResetDashboardParams(dashboardId: dashboardId), null)`. In the reference example application (`example/lib/main.dart`), the AppBar's `restart_alt` icon button ("Reset to template") invokes `_reset()`, which calls `widget.service.reset(board.id)` and passes the returned `Dashboard` to `_persist(updated)`. Because `reset` has already synchronized both the repository and the port, `_persist` performs an idempotent second save while updating the Flutter widget state to render the restored grid immediately. Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L97-L103), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L210-L215), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L242-L247)

To continue exploring the business logic layer and error contracts, proceed to [Typed Error Taxonomy and Exception Handling](19-typed-error-taxonomy-and-exception-handling), or review the underlying persistence contracts in [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport).