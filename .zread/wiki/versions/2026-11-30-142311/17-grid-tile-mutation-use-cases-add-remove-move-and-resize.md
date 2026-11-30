Grid tile mutation is the write-side core of the dashboard domain: four small, single-responsibility use cases that each load a `Dashboard` aggregate, apply one guarded change to its ordered `tiles` list, and persist the result through the repository. This page dissects the shared execution skeleton they all inherit, then examines each mutation's distinct validation contract, the immutable update mechanics, and the typed error taxonomy that callers rely on. Understanding these four use cases is the key to reasoning about every state change a live dashboard grid can undergo.

## The Shared Mutation Skeleton

All four use cases are structurally identical, differing only in their parameter object and the single validation/transform step between load and persist. Each extends Zuraffa's `UseCase<Dashboard, Params>` base, receives a `DashboardRepository` through its constructor, and implements `execute(params, cancelToken)` as a fixed five-phase pipeline: a cooperative cancellation checkpoint, an aggregate load by id, a guard, an immutable `copyWith` rebuild of the tile list, and a persist-and-return. This uniformity is deliberate — it means the four mutations compose predictably and share identical failure and cancellation semantics.

```mermaid
flowchart TD
    A["execute(params, cancelToken)"] --> B["cancelToken?.throwIfCancelled()"]
    B --> C["repository.get(QueryParams id=dashboardId)"]
    C -->|unknown id| E1["DashboardNotFoundException"]
    C --> D{"guard / transform"}
    D -->|add: duplicate id| E2["DuplicateTileException"]
    D -->|remove/move/resize: absent tile| E3["TileNotFoundException"]
    D -->|move/resize: bad geometry| E4["ArgumentError (TilePlacement.create)"]
    D -->|valid| F["dashboard.copyWith(tiles: rebuilt list)"]
    F --> G["repository.update(updated)"]
    G --> H["returns updated Dashboard"]
```

The load phase is shared verbatim across all four: `_repository.get(QueryParams<Dashboard>(params: {'id': params.dashboardId}))`. Because the repository throws `DashboardNotFoundException` when no board matches the id, every mutation inherits that failure for free before any tile-level logic runs. The persist phase is likewise uniform — `return _repository.update(updated)` — so the mutated aggregate is written back and the fresh copy is returned to the caller in one step.

Sources: [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L24-L41), [remove_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/remove_tile_usecase.dart#L23-L39), [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L32-L58), [resize_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/resize_tile_usecase.dart#L32-L58)

## Add: Appending a Tile with Duplicate Rejection

`AddTileUseCase` is the only mutation that accepts a full `DashboardTile` value rather than a bare id, because it must construct the new grid entry from scratch. Its parameter object `AddTileParams` carries the target `dashboardId` and the `tile` to append. After loading the aggregate, the guard rejects any tile whose `id` already exists on the board — `dashboard.tiles.any((t) => t.id == params.tile.id)` — raising the typed `DuplicateTileException`. When the id is fresh, the tile is appended immutably via `copyWith(tiles: [...dashboard.tiles, params.tile])`, preserving the existing order and placing the newcomer last.

The duplicate check is what enforces the entity-level invariant that tile ids are unique *within* a dashboard; the `Dashboard` entity itself documents that this uniqueness is enforced by the use cases rather than the entity. The test suite confirms both the happy path (the tile is appended and the mutation persists) and the two failure modes: a repeated id yields `DuplicateTileException`, and an unknown dashboard id yields `DashboardNotFoundException`.

Sources: [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L8-L41), [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L8-L10), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L126-L174)

## Remove: Filtering by Id with Typed Absence

`RemoveTileUseCase` takes only a `tileId` and rebuilds the list by exclusion: `dashboard.tiles.where((t) => t.id != params.tileId).toList()`. Its guard is the mirror image of Add's — if no tile matches the id, it raises `TileNotFoundException` rather than silently succeeding. This makes removal idempotent-hostile by design: removing an absent tile is a caller error surfaced as a typed exception, not a no-op. The test confirms that after removal the board is empty and that a second removal of the same id throws `TileNotFoundException`.

Sources: [remove_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/remove_tile_usecase.dart#L7-L39), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L177-L217)

## Move: Repositioning with Span Preservation

`MoveTileUseCase` changes only a tile's grid coordinate, leaving its footprint intact. It locates the target tile, then rebuilds a fresh `TilePlacement` through the guarded factory `TilePlacement.create`, passing the **new** `row`/`column` but the **existing** `rowSpan`/`colSpan` pulled from `target.first.placement`. The tile list is then rebuilt with a comprehension that swaps in `t.copyWith(placement: placement)` for the matching id and leaves every other tile untouched. An unknown tile id raises `TileNotFoundException` before any geometry work begins.

Because the new position flows through `TilePlacement.create`, a negative `row` or `column` is rejected with an `ArgumentError` carrying the offending field name — the geometry guard is centralized in the value object rather than duplicated in the use case. The test verifies that after a move to `(row: 2, column: 3)` the position updates while `rowSpan` remains `1`, confirming spans are untouched by a move.

Sources: [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L8-L58), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L15-L42), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L220-L273)

## Resize: Span Adjustment with Position Preservation

`ResizeTileUseCase` is the orthogonal counterpart to Move: it changes only the footprint, keeping the anchor fixed. It rebuilds a `TilePlacement` via `TilePlacement.create` using the **existing** `row`/`column` from `target.first.placement` and the **new** `rowSpan`/`colSpan` from the params. The same immutable list-comprehension swap applies, and an unknown tile id again raises `TileNotFoundException`.

The guarded factory enforces that spans are at least one: a `rowSpan` or `colSpan` below `1` throws `ArgumentError`. The test exercises this boundary explicitly — resizing to `rowSpan: 0` throws `throwsArgumentError` — while a valid resize to `2 × 3` updates both spans and leaves `row` unchanged at `1`. Move and Resize together therefore cover the full two-dimensional placement space: Move owns the position axes, Resize owns the span axes, and neither disturbs the other's fields.

Sources: [resize_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/resize_tile_usecase.dart#L8-L58), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L30-L35), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L276-L343)

## Mutation Comparison and Guard Matrix

The four use cases share a skeleton but diverge along three axes: what they accept, which typed error they raise on a missing tile, and whether they touch position, spans, or the tile set itself. The table below makes these differences explicit.

| Use Case | Input | Missing-tile error | Position | Spans | Tile set |
|---|---|---|---|---|---|
| **Add** | full `DashboardTile` | `DuplicateTileException` (on collision) | from tile | from tile | appends one |
| **Remove** | `tileId` | `TileNotFoundException` | — | — | removes one |
| **Move** | `tileId`, `row`, `column` | `TileNotFoundException` | updated | preserved | unchanged |
| **Resize** | `tileId`, `rowSpan`, `colSpan` | `TileNotFoundException` | preserved | updated | unchanged |

Geometry validation is not a typed Zuraffa exception but a plain `ArgumentError` raised inside `TilePlacement.create`, which is why Move and Resize surface two distinct failure classes: `TileNotFoundException` for an unknown id and `ArgumentError` for out-of-range coordinates or spans. This separation keeps the *domain* errors (missing/duplicate tiles) in the typed taxonomy while delegating *value* validation to the value object.

Sources: [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L33-L39), [remove_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/remove_tile_usecase.dart#L32-L37), [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L41-L56), [resize_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/resize_tile_usecase.dart#L41-L56)

## Wiring Through the DashboardService Facade

Callers never touch these use cases directly; the `DashboardService` facade instantiates all four in its constructor and exposes them as four concise methods — `addTile`, `removeTile`, `moveTile`, and `resizeTile` — each forwarding to `execute` with a `null` cancellation token. This facade is the single public entry point hosts resolve from GetIt, so the mutation use cases remain an internal implementation detail behind a stable, ergonomic API. Each service method returns the updated `Dashboard`, letting callers chain a mutation directly into a re-render.

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L18-L40), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L61-L95)

## Where to Go Next

Having mastered the four grid mutations, continue with **[Default Template Restoration and Reset Logic](18-default-template-restoration-and-reset-logic)** to see how the reset use case rebuilds a board from its default template, or return to **[Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases)** for the create/list/get/save half of the write surface. For the error contracts these mutations raise, see **[Typed Error Taxonomy and Exception Handling](19-typed-error-taxonomy-and-exception-handling)**, and for how the mutated aggregate is serialized and compared, see **[Immutable State Management: copyWith, Patch, and JSON Serialization](11-immutable-state-management-copywith-patch-and-json-serialization)**.