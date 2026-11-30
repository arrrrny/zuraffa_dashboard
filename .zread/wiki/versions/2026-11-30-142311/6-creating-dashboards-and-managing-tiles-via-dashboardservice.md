`DashboardService` is the single friendly entry point to the entire dashboard feature. Instead of wiring up repositories, datasources, and nine separate use cases yourself, you resolve one facade from GetIt and call high-level methods like `create`, `addTile`, `moveTile`, and `reset`. Under the hood each method simply delegates to a dedicated use case, so you get clean-architecture guarantees (typed errors, guarded placement, dual persistence) without the ceremony. This page walks a beginner through the full lifecycle: bootstrapping the service, creating a board, adding and arranging tiles, and persisting or resetting the result. The service is intentionally thin — it holds no logic of its own, only references to the use cases it composes in its constructor.

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L15-L40)

## How the Facade Is Wired

Before you can call anything, the dependency stack must be registered. `registerDashboardDependencies(getIt)` registers the port, datasource, repository, every use case, and finally the `DashboardService` itself as lazy singletons. Once registered, `getIt<DashboardService>()` hands you the ready-to-use facade. The example app performs exactly this two-line bootstrap at startup.

```dart
final getIt = GetIt.instance;
registerDashboardDependencies(getIt);
final dashboards = getIt<DashboardService>();
```

The service constructor takes a `DashboardPort` (the persistence contract) and a `DashboardRepository` (the domain state store), then internally instantiates each use case with those dependencies. This means the methods you call are one-to-one wrappers over use cases — `create` maps to `CreateDashboardUseCase`, `addTile` to `AddTileUseCase`, and so on. Every wrapper passes `null` as the `CancelToken`, so the simple facade API is cancellation-free while the underlying use cases still support it for advanced callers.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L105), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L18-L40)

The diagram below shows the request path from your code, through the facade, into a use case, and out to the two persistence faces.

```mermaid
flowchart TD
    App["Your app code"] -->|"getIt&lt;DashboardService&gt;()"| Svc["DashboardService facade"]
    Svc -->|"create / list / get"| UC1["Lifecycle use cases"]
    Svc -->|"addTile / removeTile / moveTile / resizeTile"| UC2["Tile use cases"]
    Svc -->|"save / reset"| UC3["Persistence use cases"]
    UC1 --> Repo["DashboardRepository"]
    UC2 --> Repo
    UC3 --> Repo
    UC3 --> Port["DashboardPort (layout snapshot)"]
```

## The Service API at a Glance

Every method returns a `Future`, and the mutating methods return the updated `Dashboard` so you can chain calls without re-fetching. The table below summarizes the full surface.

| Method | Purpose | Returns | Delegates to |
|---|---|---|---|
| `create({id, title, owner})` | Create and persist an empty, non-default board | `Dashboard` | `CreateDashboardUseCase` |
| `list(owner)` | List boards owned by a scope | `List<Dashboard>` | `ListDashboardsUseCase` |
| `get(id)` | Load a board by id | `Dashboard` | `GetDashboardUseCase` |
| `save(dashboard)` | Persist through repository **and** port | `void` | `SaveDashboardUseCase` |
| `addTile(dashboardId, tile)` | Append a tile, rejecting duplicate ids | `Dashboard` | `AddTileUseCase` |
| `removeTile(dashboardId, tileId)` | Remove a tile by id | `Dashboard` | `RemoveTileUseCase` |
| `moveTile(dashboardId, tileId, {row, column})` | Reposition a tile, spans unchanged | `Dashboard` | `MoveTileUseCase` |
| `resizeTile(dashboardId, tileId, {rowSpan, colSpan})` | Resize a tile, position unchanged | `Dashboard` | `ResizeTileUseCase` |
| `reset(dashboardId)` | Restore the owner's default template | `Dashboard` | `ResetDashboardUseCase` |
| `layouts()` | Read persisted layout snapshots (diagnostics) | `Map<String, List<DashboardTile>>` | `DashboardPort.loadLayouts` |

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L103)

## Step 1 — Create a Dashboard

`create` builds an empty, non-default board and persists it immediately. It requires three non-empty strings — `id`, `title`, and `owner`. If the `id` already exists, the call throws a typed `DuplicateDashboardException`; empty fields raise an `ArgumentError`. The example seeds its board only after confirming it does not already exist, catching `DashboardNotFoundException` from a prior `get`.

```dart
final board = await dashboards.create(
  id: 'main',
  title: 'Sales Dashboard',
  owner: 'demo-user',
);
```

The `owner` is a scope key (typically a user id) used later by `list` and by `reset` to locate the default template. A freshly created board always starts with an empty `tiles` list and `isDefault: false`.

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L20-L57), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L83-L104)

## Step 2 — Add Tiles

Each tile is a `DashboardTile` carrying a unique `id`, a `type` discriminator, a `title`, a `TilePlacement`, an `enabled` flag, and an opaque JSON-encodable `config` map. `addTile` appends the tile to the board and persists the mutation, returning the updated board. Adding a tile whose `id` already exists on that board throws `DuplicateTileException`. Notice the example guards its seeding loop with a `try/catch` on that exact error.

```dart
var current = await dashboards.addTile(
  board.id,
  DashboardTile(
    id: 'tile.sales',
    type: 'chart.bar',
    title: 'Sales by region',
    placement: TilePlacement.create(
      row: 0, column: 1, rowSpan: 1, colSpan: 2,
    ),
    enabled: true,
    config: {'values': [42, 68, 55, 90, 74]},
  ),
);
```

Prefer `TilePlacement.create(...)` over the raw generated constructor: it is the guarded factory that enforces `row`/`column >= 0` and `rowSpan`/`colSpan >= 1`. Both `enabled` and `isDefault` are required named parameters in the generated constructors, so you must supply them explicitly.

Sources: [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L16-L41), [dashboard_tile.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L8-L30), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L15-L42)

## Step 3 — Move and Resize Tiles

`moveTile` repositions a tile to a new `row`/`column` while keeping its existing spans, and `resizeTile` changes the spans while keeping the current position. Both rebuild the placement through the guarded `TilePlacement.create`, so invalid coordinates or spans fail fast with an `ArgumentError`. If the target tile id is unknown, both throw `TileNotFoundException`. Each call returns the updated board.

```dart
// Move tile.sales to row 1, column 1 (spans preserved)
board = await dashboards.moveTile(board.id, 'tile.sales', row: 1, column: 1);

// Resize it to 2x2 (position preserved)
board = await dashboards.resizeTile(
  board.id, 'tile.sales', rowSpan: 2, colSpan: 2,
);
```

Sources: [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L23-L58), [resize_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/resize_tile_usecase.dart#L23-L58)

## Step 4 — Remove Tiles

`removeTile` deletes the tile matching `tileId` from the board and persists the result. Removing an id that is not present throws `TileNotFoundException`, so you can safely attempt removal and handle the typed error if the tile was already gone.

```dart
board = await dashboards.removeTile(board.id, 'tile.sales');
```

Sources: [remove_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/remove_tile_usecase.dart#L15-L39)

## Step 5 — Save and Reset

The tile and lifecycle mutations persist through the repository automatically, but `save` is the explicit way to write a board through **both** persistence faces: the repository (domain state) and the port (the layout snapshot that native adapters mirror). Call `save` after making in-memory edits you want mirrored to native storage. `reset` restores a board's tiles from the owner's default template — the board flagged `isDefault` for the same owner — or to empty when no template exists, then mirrors the reset through the port.

```dart
await dashboards.save(board);          // persist through repository + port
final restored = await dashboards.reset(board.id); // restore default template
```

Sources: [save_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/save_dashboard_usecase.dart#L14-L31), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L14-L44)

## The Complete Journey

The example's `bootstrap` function ties every step together into the canonical flow: try to load an existing board, and if absent, create it, add the template tiles (tolerating duplicates), and save. The test suite asserts the same create → add → move → save path and then reads the layout back through `layouts()` to confirm persistence.

```mermaid
flowchart LR
    A["get(id)"] -->|"DashboardNotFoundException"| B["create(...)"]
    B --> C["addTile(...) loop"]
    C --> D["save(...)"]
    A -->|"found"| E["use existing board"]
    D --> F["layouts() snapshot"]
```

| Phase | Call | Guards against |
|---|---|---|
| Load or seed | `get` → `create` | `DashboardNotFoundException` |
| Populate | `addTile` (loop) | `DuplicateTileException` |
| Arrange | `moveTile` / `resizeTile` | `TileNotFoundException`, invalid placement |
| Persist | `save` | — (writes repository + port) |
| Restore | `reset` | missing template → empty board |

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L83-L105), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L9-L51)

## Troubleshooting

| Symptom | Typed error | Cause / fix |
|---|---|---|
| `create` fails | `DuplicateDashboardException` | The `id` already exists; use a fresh id or `get` first |
| `create` throws `ArgumentError` | — | `id`, `title`, or `owner` was empty |
| `addTile` fails | `DuplicateTileException` | A tile with that `id` is already on the board |
| `moveTile` / `resizeTile` / `removeTile` fail | `TileNotFoundException` | The `tileId` is not on that board |
| Placement rejected | `ArgumentError` | `row`/`column` negative or span < 1 — use `TilePlacement.create` |

All four typed errors extend `ZuraffaPlatformException` and carry stable wire codes (`dashboard_not_found`, `tile_not_found`, `duplicate_tile`, `duplicate_dashboard`), so you can catch either the class or match on `code`.

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L3-L41)

## Where to Go Next

Now that you can drive the service directly, see how the returned boards render as an interactive grid in [Building Interactive Dashboard Grids in Flutter](7-building-interactive-dashboard-grids-in-flutter). To handle failures and long-running calls gracefully, continue with [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens). For the internal mechanics behind each method, explore [Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases) and [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize).