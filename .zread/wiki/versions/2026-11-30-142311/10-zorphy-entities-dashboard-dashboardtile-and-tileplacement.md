The domain layer of `zuraffa_dashboard` rests on three immutable value types — **Dashboard**, **DashboardTile**, and **TilePlacement** — declared as Zorphy abstract classes and materialized into concrete, serializable, comparable classes by code generation. This page dissects their field contracts, the composition hierarchy that binds them, the guarded construction that protects grid invariants, and the generated surface each one exposes. It is the conceptual anchor for the pages that follow on immutable state management and build configuration; the deep mechanics of `copyWith`, `Patch`, and the use cases that mutate these entities live on their own pages and are only summarized here.

Sources: [data-model.md](specs/001-v6-dashboard-migration/data-model.md#L1-L50), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L1-L13)

## The Zorphy Declaration Convention

Every entity in this package follows a single, disciplined pattern: an **abstract class prefixed with `$`** carries only field getters and is annotated with `@Zorphy`, while the concrete class of the same name (without the `$`) is emitted into a sibling `.zorphy.dart` part file. The abstract `$Dashboard`, `$DashboardTile`, and `$TilePlacement` declarations therefore act as the *source of truth* for shape, and the generator is responsible for producing the constructor, mutators, equality, and serialization that a hand-written immutable class would otherwise require. All three are configured identically with `@Zorphy(generateJson: true, generateCompareTo: true)`, which switches on both JSON serialization and the structural `compareTo` diff helper.

Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L1-L27), [dashboard_tile.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L1-L30), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L1-L13)

The three declarations resolve into a strict **composition hierarchy**: a `Dashboard` owns an ordered list of `DashboardTile`s, and each `DashboardTile` owns exactly one `TilePlacement`. This is a whole-part relationship where the container (`Dashboard`) aggregates its parts by reference in a `List`, while the `TilePlacement` is a true value object composed by value into its parent tile. The diagram below makes the cardinality and ownership explicit; note that `TilePlacement` is the only entity of the three that carries a hand-written static factory (`create`), which is the subject of a later section.

```mermaid
classDiagram
    class Dashboard {
        +String id
        +String title
        +String owner
        +List~DashboardTile~ tiles
        +bool isDefault
    }
    class DashboardTile {
        +String id
        +String type
        +String title
        +TilePlacement placement
        +bool enabled
        +Map~String,Object?~ config
    }
    class TilePlacement {
        +int row
        +int column
        +int rowSpan
        +int colSpan
        +create()$
    }
    Dashboard "1" o-- "many" DashboardTile : tiles (ordered)
    DashboardTile "1" *-- "1" TilePlacement : placement
```

Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L12-L27), [dashboard_tile.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L12-L30), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L9-L13)

## Dashboard: The Persisted Layout Aggregate

**Dashboard** is the aggregate root of the model — a named, persisted layout owned by a scope such as a user id. Its five fields are deliberately minimal: `id` is the unique persistence key, `title` is the human-readable display name, `owner` scopes the layout to a user, `tiles` holds the ordered board contents, and `isDefault` flags the built-in template that reset operations restore from. The entity itself enforces no field rules beyond type; the non-empty and uniqueness constraints documented in the data model are applied by the use case layer, a separation examined under [Invariant Ownership](#invariant-ownership-entity-versus-use-case) below.

| Field | Type | Role |
|-------|------|------|
| `id` | `String` | Unique identifier and persistence key (e.g. `main`) |
| `title` | `String` | Human-readable display name |
| `owner` | `String` | Scope owner the layout belongs to (e.g. user id) |
| `tiles` | `List<DashboardTile>` | Ordered tiles on the board |
| `isDefault` | `bool` | Marks the built-in default layout template |

Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L8-L27), [data-model.md](specs/001-v6-dashboard-migration/data-model.md#L10-L24)

## DashboardTile: The Grid Card

**DashboardTile** models one card on the board and is the richest of the three types. It carries a `type` discriminator (for example `chart.sales`) that downstream rendering uses to select a widget, a `placement` value object that fixes its grid position and span, an `enabled` flag that governs whether the tile renders live or as a placeholder, and a `config` map that acts as an **opaque, JSON-encodable payload** whose internal shape the domain layer never inspects. Because `config` is typed `Map<String, Object?>`, tiles of the same `type` can carry arbitrary structured data without any change to the entity definition.

| Field | Type | Role |
|-------|------|------|
| `id` | `String` | Unique identifier within its dashboard |
| `type` | `String` | Tile-kind discriminator (e.g. `chart.sales`) |
| `title` | `String` | Human-readable display name |
| `placement` | `TilePlacement` | Grid position + span |
| `enabled` | `bool` | Disabled tiles render as placeholders |
| `config` | `Map<String, Object?>` | Opaque JSON-encodable payload |

Sources: [dashboard_tile.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L8-L30), [data-model.md](specs/001-v6-dashboard-migration/data-model.md#L26-L37)

## TilePlacement: The Guarded Value Object

**TilePlacement** is the only one of the three declared with an explicit invariant guard. Its four integer fields — `row`, `column`, `rowSpan`, `colSpan` — use zero-based positions and one-based spans, and the static `create` factory validates these bounds before returning an instance, throwing a targeted `ArgumentError.value` for each violation. Crucially, the generated constructor stays *plain* (unguarded), so the invariant is enforced only at the `create` seam; the use cases that move or resize a tile route through this factory precisely so that no invalid placement can enter the system. This is a deliberate design choice: the entity declaration remains a pure data shape, while `create` becomes the single sanctioned entry point for validated construction.

```mermaid
flowchart TD
    A["TilePlacement.create(row, column, rowSpan, colSpan)"] --> B{"row >= 0?"}
    B -- no --> E1["ArgumentError: row"]
    B -- yes --> C{"column >= 0?"}
    C -- no --> E2["ArgumentError: column"]
    C -- yes --> D{"rowSpan >= 1?"}
    D -- no --> E3["ArgumentError: rowSpan"]
    D -- yes --> F{"colSpan >= 1?"}
    F -- no --> E4["ArgumentError: colSpan"]
    F -- yes --> G["return TilePlacement(...)"]
```

Sources: [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L6-L43), [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L45-L50), [resize_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/resize_tile_usecase.dart#L45-L50)

## What Code Generation Produces

For each `$`-prefixed declaration, the Zorphy generator emits a concrete class plus a family of companion members, and the `json_serializable` builder emits a second `.g.dart` part for wire format. The pipeline is uniform across all three entities: the abstract declaration feeds two generators whose outputs are `part` files of the same library, so the public API surface is identical in structure regardless of which entity you inspect.

```mermaid
flowchart LR
    A["$Entity\n@Zorphy(generateJson, generateCompareTo)"] --> B["ZorphyGenerator\n.entity.zorphy.dart"]
    A --> C["JsonSerializableGenerator\n.entity.g.dart"]
    B --> D["constructor · copyWith · copyWithField\nPatch · == / hashCode · toString\nFields · compareTo · toJsonLean"]
    C --> E["fromJson · toJson\n(checked, explicitToJson)"]
```

Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L5-L11), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L5-L11), [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L1-L8)

The generated companion is where the immutability and query ergonomics come from. The table below maps each generated member to its purpose, using `Dashboard` as the reference; `DashboardTile` and `TilePlacement` produce the exact same set with their own field lists. The `Fields` descriptors and `Patch` builders are the machinery that the broader immutable-state and query layers build upon, and are covered in depth on the [Immutable State Management](11-immutable-state-management-copywith-patch-and-json-serialization) page.

| Generated Member | Kind | Purpose |
|------------------|------|---------|
| `Dashboard(...)` | Constructor | Plain, required-field construction |
| `copyWith({...})` | Method | Field-wise copy; `null` keeps the current value |
| `copyWithField(field, value)` | Method | Type-safe single-field copy via a `Field` descriptor |
| `patchWithDashboard(patch)` | Method | Applies a `DashboardPatch` map of changes |
| `operator ==` / `hashCode` | Override | Structural equality over all fields |
| `toString()` | Override | Readable field dump |
| `toJsonLean()` / `toJson()` | Method | Serialization, with/without `__typename` sanitizing |
| `DashboardPatch` | Class | Fluent builder with `withX` and nested `updateTilesAt` |
| `DashboardFields` | Class | `Field` descriptors for query construction |
| `compareToDashboard(other)` | Extension | Field-level diff map of changed values |
| `hasX` / `noX` helpers | Extension | Convenience predicates (e.g. `hasTiles`, `noTiles`) |

Sources: [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L34-L73), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L138-L231), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L233-L340)

Two generated details deserve emphasis because they show the generator is *shape-aware*, not merely mechanical. First, `DashboardPatch` emits a bespoke `updateTilesAt(index, patch)` helper that patches a single tile inside the list without disturbing its neighbors — the list field is treated as a first-class nested structure. Second, `DashboardTilePatch` emits `withPlacementPatch` and `withPlacementPatchFunc` so a nested `TilePlacement` can be patched in place, again reflecting the composition hierarchy rather than a flat field set.

Sources: [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L260-L274), [dashboard_tile.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L283-L296)

## JSON Serialization and Round-Tripping

Serialization is delegated to `json_serializable`, whose output recurses through the composition hierarchy automatically. The `Dashboard` codec decodes and encodes each nested `DashboardTile`, and the `DashboardTile` codec in turn delegates to `TilePlacement.fromJson` / `.toJson`, so a whole board round-trips through a single `toJson`/`fromJson` call at the root. Decoding is **checked** (`$checkedCreate`) and numeric fields are coerced with `(v as num).toInt()`, which makes the wire format tolerant of JSON numbers arriving as doubles while still rejecting structurally malformed input.

| Entity | `fromJson` Behavior | `toJson` Behavior |
|--------|--------------------|-------------------|
| `TilePlacement` | Reads four ints via `(v as num).toInt()` | Emits `row`, `column`, `rowSpan`, `colSpan` |
| `DashboardTile` | Delegates `placement` to `TilePlacement.fromJson`; `config` cast to `Map<String, dynamic>` | Delegates `placement` to `.toJson()`; passes `config` through |
| `Dashboard` | Maps each list entry through `DashboardTile.fromJson` | Maps each tile through `.toJson()` |

Sources: [tile_placement.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.g.dart#L9-L26), [dashboard_tile.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.g.dart#L9-L33), [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L9-L32)

## Invariant Ownership: Entity Versus Use Case

A subtle but architecturally important property of this model is that **the entities are deliberately permissive and the use cases are the enforcement boundary**. The `Dashboard` and `DashboardTile` constructors accept any strings — including empty ones — and never check tile-id uniqueness; those rules are documented in the data model as use-case responsibilities. Concretely, `CreateDashboardUseCase` rejects empty `id`/`title`/`owner` and duplicate dashboard ids before constructing a `Dashboard` with `tiles: const []` and `isDefault: false`, while `AddTileUseCase` scans existing tiles and raises `DuplicateTileException` before appending. `TilePlacement` is the partial exception: it owns its own bound-checking through `create`, but even there the *decision to call* `create` belongs to the move and resize use cases.

| Rule | Enforced By | Mechanism |
|------|-------------|-----------|
| `row`/`column` ≥ 0, spans ≥ 1 | `TilePlacement.create` (entity) | Guarded static factory |
| Non-empty `id`/`title`/`owner` | `CreateDashboardUseCase` | Explicit `ArgumentError.value` checks |
| Unique dashboard id | `CreateDashboardUseCase` | `DuplicateDashboardException` on collision |
| Unique tile id within a board | `AddTileUseCase` | `DuplicateTileException` on collision |
| Reset restores the `isDefault` template | `ResetDashboardUseCase` | Filters owner boards by `isDefault` |

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L33-L56), [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L33-L39), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L32-L42), [data-model.md](specs/001-v6-dashboard-migration/data-model.md#L48-L50)

This separation yields a clean layering: the entities remain trivially testable, serializable data carriers with no dependency on the repository or error taxonomy, while the business rules that give the model meaning live in the use case layer. The typed exceptions raised at that boundary — `DashboardNotFoundException`, `TileNotFoundException`, `DuplicateTileException`, and `DuplicateDashboardException` — are thin subclasses of Zuraffa's platform exception and are catalogued fully on the [Typed Error Taxonomy](19-typed-error-taxonomy-and-exception-handling) page.

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L7-L41), [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L41-L44)

## Where the Entities Sit in the Package

The three declarations are the bottom of a clean-architecture stack: they depend only on `zorphy_annotation`, never on the repository, data sources, or platform interface that sit above them. The package's public barrel re-exports each entity library directly, so consumers import `package:zuraffa_dashboard/zuraffa_dashboard.dart` and receive `Dashboard`, `DashboardTile`, and `TilePlacement` alongside the service and use cases. The build configuration that drives their generation — `zorphy:zorphy` and `json_serializable` scoped to `lib/src/**` and `test/**` — is detailed on the [Configuring build.yaml and Generated Companions](12-configuring-build-yaml-and-generated-companions) page.

Sources: [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L22-L33), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L9-L12), [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20)

## Where to Go Next

Having established the shape and generation of the three entities, the natural progression is to see how their generated members are actually driven. Continue to [Immutable State Management: copyWith, Patch, and JSON Serialization](11-immutable-state-management-copywith-patch-and-json-serialization) for the mechanics of the copy and patch surface summarized here, then to [Configuring build.yaml and Generated Companions](12-configuring-build-yaml-and-generated-companions) for the generator configuration. To see these entities in motion, read [Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases) and [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize), which exercise the invariant boundaries described above.