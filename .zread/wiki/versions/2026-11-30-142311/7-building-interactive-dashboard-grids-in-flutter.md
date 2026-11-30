This tutorial walks you through the interactive grid layer that ships with the `zuraffa_dashboard` example app: a `StatelessWidget` that renders persisted `DashboardTile` objects on an absolutely-positioned canvas, supports **long-press drag-to-swap**, **add**, **remove**, and **reset**, and pushes every mutation back through the `DashboardService` facade so the layout survives an app restart. By the end you will understand how a `TilePlacement` value object becomes pixel geometry, how Flutter's `LongPressDraggable`/`DragTarget` pair maps onto the `moveTile` use case, and how a small stateful host keeps the on-screen grid in sync with the persisted board. The grid code is intentionally framework-agnostic Flutter: only the `DashboardService` calls tie it to the package, so you can lift `dashboard_grid.dart` into any host.

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L1-L22), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L107-L131)

## The Big Picture: From Placement Data to Interactive Pixels

An interactive grid is a translation problem repeated on every frame: the domain hands you a list of tiles, each carrying a `TilePlacement` (row, column, rowSpan, colSpan), and the widget layer must convert those abstract coordinates into `Positioned` rectangles, then wire gestures back into domain mutations. The flow below traces one complete drag-to-swap cycle, which is the most complex interaction the example supports.

```mermaid
flowchart TD
    A[User long-presses a TileCard] --> B[LongPressDraggable emits tile.id]
    B --> C[User drops on another tile]
    C --> D[DragTarget.onAcceptWithDetails]
    D --> E[onMove dragged to target cell]
    E --> F[DashboardService.moveTile]
    F --> G[MoveTileUseCase: TilePlacement.create + copyWith]
    G --> H[Repository.update persists board]
    H --> I[_persist calls service.save]
    I --> J[setState rebuilds DashboardGrid]
    J --> K[Stack re-positions all tiles]
```

The key insight for beginners: the grid widget itself holds **no state**. It is a pure function of `tiles` plus two callbacks (`onMove`, `onRemove`). All mutation, persistence, and re-rendering live in the host page. This separation is what makes the grid trivially testable and reusable.

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L7-L19), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L159-L176)

## Widget Composition

Before touching gesture code, understand the widget tree the grid builds. `LayoutBuilder` measures available width, `Stack`+`Positioned` place each tile, and each tile is a `DragTarget` wrapping a `TileCard` that is itself a `LongPressDraggable`.

```mermaid
flowchart TB
    Page[DashboardPage Scaffold] --> Grid[DashboardGrid StatelessWidget]
    Grid --> LB[LayoutBuilder]
    LB --> SV[SingleChildScrollView + SizedBox height]
    SV --> ST[Stack]
    ST --> P[Positioned per tile]
    P --> DT[DragTarget String]
    DT --> TC[TileCard]
    TC --> LD[LongPressDraggable String]
    LD --> CD[Card scaffold + type body]
```

The `String` payload carried by both `LongPressDraggable` and `DragTarget` is the tile's `id` — a stable identifier that lets the drop handler look up both the dragged and target tiles from the current `tiles` list.

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L24-L84), [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L87-L106)

## Step 1: Compute the Grid Geometry

The grid uses fixed metrics — a `12`-pixel gap and a `150`-pixel row height — and derives everything else from the tile placements. The total content height is the furthest occupied row times the row height plus gaps, so the `SingleChildScrollView` can scroll a tall board. Cell width is computed inside a `LayoutBuilder` so it adapts to any screen width.

| Metric | Constant | Purpose |
|---|---|---|
| `_gap` | `12.0` | Spacing between and around cells |
| `_rowHeight` | `150.0` | Fixed height of one grid row |
| `columns` | `4` (default) | Number of columns per row |
| `cellWidth` | derived | `(maxWidth - (columns+1)*gap) / columns` |
| `contentHeight` | derived | `maxRow*rowHeight + (maxRow+1)*gap` |

The `_positionedFor` method turns a tile's placement into a `Positioned` rectangle. Note how spans expand the width/height by adding `(span-1)*gap`, so a `colSpan: 2` tile physically covers two cells plus the gutter between them.

```dart
final left = _gap + tile.placement.column * (cellWidth + _gap);
final top = _gap + tile.placement.row * (_rowHeight + _gap);
final width = tile.placement.colSpan * cellWidth + (tile.placement.colSpan - 1) * _gap;
final height = tile.placement.rowSpan * _rowHeight + (tile.placement.rowSpan - 1) * _gap;
```

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L21-L58)

## Step 2: Make Tiles Draggable and Droppable

Each tile is wrapped in a `DragTarget<String>` whose `builder` returns a `TileCard`. The `TileCard` wraps its `Card` in a `LongPressDraggable<String>` carrying `tile.id` as data. The `feedback` and `childWhenDragging` use `FractionalTranslation` and `Opacity` to give visual feedback while dragging without rebuilding the grid.

The drop handler is where the domain connection happens. When a tile is dropped onto another, `onAcceptWithDetails` extracts the dragged id, finds both tiles, and **awaits two `onMove` calls sequentially** — first moving the dragged tile onto the target's anchor cell, then moving the target onto the dragged tile's original cell. The `await` ordering matters: the second move must observe the first move's persisted state, otherwise both tiles would target stale coordinates.

| Interaction | Widget | Payload | Handler |
|---|---|---|---|
| Pick up a tile | `LongPressDraggable<String>` | `tile.id` | `onMove` via drop |
| Drop target | `DragTarget<String>` | `tile.id` | `onAcceptWithDetails` |
| Remove a tile | `InkWell` close icon | none | `onRemove(tile)` |

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L60-L106), [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L127-L127)

## Step 3: Render Tile Bodies by Type

`TileCard._body` switches on `tile.type` to render one of four demo renderers. This is a presentation concern only — the `config` map is an opaque `Map<String, Object?>` from the domain, and the widget layer decodes it defensively with `_doubles` and `_strings` helpers that tolerate missing or malformed values.

| `tile.type` | Renderer | Config keys read |
|---|---|---|
| `stat` | Big number + colored delta text | `value`, `delta` |
| `chart.bar` | `_BarChart` (CustomPaint bars) | `values`, `labels` |
| `chart.line` | `_LineChart` (CustomPaint path) | `values` |
| `list` | Numbered `ListView` rows | `items` |
| default | "Unknown type" text | — |

The `enabled` flag is honored in `_scaffold`: a disabled tile renders with `theme.disabledColor` at 30% alpha, giving a placeholder appearance without removing it from the grid.

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L108-L197)

## Step 4: Wire the Host Page to the Service

The host `_DashboardPageState` owns the single source of truth (`_board`) and exposes four mutation methods that each follow the same **mutate-then-persist** pattern: call a `DashboardService` method to get an updated `Dashboard`, then `_persist` saves it and calls `setState`. The grid receives `board.tiles` plus the `_moveTile` and `_removeTile` callbacks.

```mermaid
sequenceDiagram
    participant U as User
    participant G as DashboardGrid
    participant P as _DashboardPageState
    participant S as DashboardService
    participant R as Repository/Port
    U->>G: long-press drag / tap close / FAB
    G->>P: onMove(tile,row,col) / onRemove(tile)
    P->>S: moveTile / removeTile / addTile / reset
    S->>R: use case → repository.update
    R-->>S: updated Dashboard
    S-->>P: updated Dashboard
    P->>S: save(board)
    P->>P: setState(_board = board)
    P-->>G: rebuild with new tiles
```

| Host method | Service call | Grid trigger |
|---|---|---|
| `_moveTile` | `service.moveTile(id, tileId, row, column)` | drag-drop swap |
| `_removeTile` | `service.removeTile(id, tileId)` | close icon |
| `_addTile` | `service.addTile(id, tile)` | extended FAB |
| `_reset` | `service.reset(id)` | AppBar restart icon |

Adding a tile requires choosing a free cell. `_firstFreeCell` builds a set of all occupied `(row, column)` pairs by expanding each tile's spans, then scans up to 32 rows × 4 columns for the first gap — a simple first-fit placement strategy suitable for a demo.

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L133-L231), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L61-L99)

## Step 5: Understand What the Service Does Under the Hood

Every grid callback resolves to a use case that loads the board, validates the mutation, applies an immutable `copyWith`, and persists via the repository. `MoveTileUseCase` is representative: it fetches the dashboard, raises `TileNotFoundException` for an unknown tile, rebuilds the placement through the guarded `TilePlacement.create` (keeping spans unchanged), and updates only the matching tile in the list.

```mermaid
flowchart LR
    subgraph UseCase[MoveTileUseCase.execute]
      A[repository.get] --> B{tile exists?}
      B -- no --> E[throw TileNotFoundException]
      B -- yes --> C[TilePlacement.create row/col + existing spans]
      C --> D[dashboard.copyWith tiles mapped]
      D --> F[repository.update]
    end
```

`TilePlacement.create` is the single guardrail for grid validity: `row`/`column` must be `>= 0` and `rowSpan`/`colSpan` must be `>= 1`, otherwise it throws `ArgumentError`. Because the use cases route all placement changes through this factory, the UI never has to re-validate coordinates.

Sources: [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L27-L59), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L18-L42)

## Before / After: Adding Interactivity to a Static Grid

The table below contrasts a naive static grid with the interactive version, highlighting exactly which lines introduce behavior.

| Aspect | Static grid (before) | Interactive grid (after) |
|---|---|---|
| Widget type | `StatelessWidget` with `Stack` of `Positioned` | Same, plus `DragTarget` per tile |
| Tile wrapper | `Card` directly | `LongPressDraggable` → `Card` |
| Move behavior | none | `onMove` callback → `service.moveTile` |
| Remove behavior | none | `InkWell` → `onRemove` → `service.removeTile` |
| State sync | none | `_persist` → `setState` rebuild |
| Persistence | none | `service.save` after each mutation |

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L52-L106), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L149-L176)

## Bootstrapping the Board

Before the grid can render anything, the board must exist. The `bootstrap` function tries `dashboards.get(kBoardId)`; on `DashboardNotFoundException` it creates the board and seeds it either from persisted layouts (`dashboards.layouts()`) or from `defaultTemplateTiles`. Each tile is added with `addTile`, swallowing `DuplicateTileException` so re-runs are idempotent. This is the same create → add → move → save journey the widget test exercises end to end.

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L72-L105), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L9-L51)

## Troubleshooting Guide

| Symptom | Likely cause | Fix |
|---|---|---|
| Tiles overlap after a drop | Second `onMove` not awaited | `await` both `onMove` calls sequentially |
| `TileNotFoundException` on move | Stale `tile.id` after a prior mutation | Re-read `_board` before mutating |
| `DuplicateTileException` on add | Tile id already on board | Generate unique ids or catch the exception |
| Grid does not scroll | `contentHeight` too small | Ensure `maxRow` fold covers all spans |
| New tile lands on occupied cell | `_firstFreeCell` scan range too small | Increase row scan bound (currently 32) |
| Layout lost after restart | `save` not called | Always `_persist` after a mutation |

Sources: [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L65-L77), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L217-L231), [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L16-L32)

## Where to Go Next

You now have a fully interactive grid backed by typed domain mutations. Continue with [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens) to learn how to react to `TileNotFoundException` and friends, or jump to [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize) for the full use-case contracts. To understand how tiles survive restarts, read [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport); for the entity shapes behind `placement` and `config`, see [Zorphy Entities: Dashboard, DashboardTile, and TilePlacement](10-zorphy-entities-dashboard-dashboardtile-and-tileplacement). If you skipped setup, return to [Setting Up the Core Package and Running the Example App](4-setting-up-the-core-package-and-running-the-example-app) first.