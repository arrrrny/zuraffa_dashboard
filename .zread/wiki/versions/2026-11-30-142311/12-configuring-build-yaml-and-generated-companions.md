In `zuraffa_dashboard`, domain models are never hand-written as mutable classes or manually paired with boilerplate JSON parsers. Instead, the package uses Dart's **`build_runner`** ecosystem configured through `packages/zuraffa_dashboard/build.yaml` to transform minimal, abstract Zorphy declarations (`$Dashboard`, `$DashboardTile`, `$TilePlacement`) into concrete, immutable classes and checked JSON codecs. Understanding how `build.yaml` orchestrates the **`zorphy`**, **`json_serializable`**, and **`source_gen`** builders—and how their generated companion files (`.zorphy.dart` and `.g.dart`) are organized, committed, and consumed—is essential for any developer extending or debugging dashboard entities.

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20), [research.md](specs/001-v6-dashboard-migration/research.md#L34-L45)

## The Build Pipeline Architecture
Before examining the configuration file line by line, it helps to visualize how a single source file in `lib/src/domain/entities/` passes through the three registered builders in `build.yaml`. In the Zuraffa ecosystem, code generation is a **two-stage, three-builder pipeline**: first, the **`ZorphyGenerator`** reads the abstract `$Entity` class decorated with `@Zorphy` and emits a concrete class annotated with `@JsonSerializable` into a `.zorphy.dart` part file; second, **`JsonSerializableGenerator`** reads that emitted annotation (or any `@JsonSerializable` class) to produce low-level `_$EntityFromJson` and `_$EntityToJson` functions in a `.g.dart` part file; finally, **`source_gen:combining_builder`** merges generator outputs into the final `.dart` part files on disk without fragment collisions.

```mermaid
flowchart TD
    subgraph Input["Hand-Written Source (`lib/src/**` or `test/**`)"]
        Src["$Dashboard / $DashboardTile / $TilePlacement<br/>@Zorphy(generateJson: true, generateCompareTo: true)"]
    end

    subgraph BuildYaml["build.yaml (`targets: $default`)"]
        B1["1. zorphy:zorphy<br/>enabled: true"]
        B2["2. json_serializable<br/>enabled: true<br/>explicit_to_json: false<br/>include_if_null: false<br/>generic_argument_factories: true"]
        B3["3. source_gen:combining_builder<br/>enabled: true"]
    end

    subgraph Output["Committed Generated Companions"]
        ZFile["<entity>.zorphy.dart<br/>Concrete class, copyWith, Patch, Fields,<br/>@JsonSerializable(explicitToJson: true, checked: true)"]
        GFile["<entity>.g.dart<br/>_$EntityFromJson ($checkedCreate)<br/>_$EntityToJson"]
    end

    Src -->|"Reads @Zorphy"| B1
    B1 -->|"Emits concrete class + @JsonSerializable"| B2
    B2 -->|"Emits _$FromJson / _$ToJson"| B3
    B3 -->|"Combines & writes part files"| ZFile
    B3 -->|"Combines & writes part files"| GFile
```

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20), [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L1-L11), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L5-L22), [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L1-L8)

## Package Dependencies and Builder Requirements in pubspec.yaml
Code generation in Dart requires a strict separation between **runtime annotations** (which must be shipped to downstream consumers of `zuraffa_dashboard`) and **build-time generators** (which are only needed on a developer's machine or CI runner when regenerating companions). In `packages/zuraffa_dashboard/pubspec.yaml`, this separation is enforced by placing `json_annotation` and `zorphy_annotation` under `dependencies`, while placing `build_runner` and `json_serializable` under `dev_dependencies`. Notice that the `zorphy` generator package itself does not need to be listed explicitly in `pubspec.yaml` because it is resolved transitively when `build_runner` loads the builder definition, while `source_gen` is likewise pulled in transitively by both `zorphy` and `json_serializable`.

| Package | Dependency Section | Role in the Pipeline |
|---|---|---|
| `zorphy_annotation` | `dependencies` (`^2.5.1`) | Provides `@Zorphy`, `Field<T, V>`, `Patch`, and `PatchBase` at compile time and runtime. |
| `json_annotation` | `dependencies` (`^4.12.0`) | Provides `@JsonSerializable` and `$checkedCreate` / `$checkedConvert` helpers used by generated `.g.dart` files. |
| `build_runner` | `dev_dependencies` (`^2.16.0`) | The CLI and execution engine (`dart run build_runner build`) that discovers `build.yaml` and runs builders. |
| `json_serializable` | `dev_dependencies` (`^6.14.1`) | Supplies the `json_serializable` builder that generates `_$EntityFromJson` and `_$EntityToJson`. |
| `zorphy` | Transitive (via builder) | Supplies the `zorphy:zorphy` builder (`ZorphyGenerator`) invoked by `build_runner`. |
| `source_gen` | Transitive (via builders) | Supplies `source_gen:combining_builder`, which merges builder outputs into part files. |

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L9-L19), [research.md](specs/001-v6-dashboard-migration/plan.md#L23-L27)

## Dissecting build.yaml: Targets, Builders, and Options
The entire build configuration for the core package resides in a concise 20-line file, `packages/zuraffa_dashboard/build.yaml`. It targets `$default` (the default build target for the package) and configures three specific builders under `builders:`. While all three builders enable generation for both production source (`lib/src/**`) and unit tests (`test/**`), only `json_serializable` defines explicit `options:`. By default, `json_serializable` in `build.yaml` sets package-wide baseline flags, while `ZorphyGenerator` stamps a class-level `@JsonSerializable(explicitToJson: true, checked: true)` annotation onto every concrete class it emits in `<entity>.zorphy.dart`, overriding `explicit_to_json` to `true` at the class scope so nested entities serialize recursively.

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L11-L12), [dashboard_tile.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L11-L12)

### Builder and Option Breakdown
Each entry in `build.yaml` controls a specific phase of companion generation. The table below details every key configured in `packages/zuraffa_dashboard/build.yaml` and its concrete effect on the generated files (`dashboard.zorphy.dart`, `dashboard_tile.zorphy.dart`, `tile_placement.zorphy.dart`, and their `.g.dart` counterparts).

| Builder Key | Configuration Key | Value in `build.yaml` | Effect on Generated Companions |
|---|---|---|---|
| `zorphy:zorphy` | `enabled` | `true` | Activates `ZorphyGenerator` to transform `abstract class $Entity` into concrete `class Entity`. |
| `zorphy:zorphy` | `generate_for` | `lib/src/**`, `test/**` | Scopes Zorphy generation strictly to library source and test directories (ignoring `example/`). |
| `json_serializable` | `enabled` | `true` | Activates `JsonSerializableGenerator` to produce `_$EntityFromJson` and `_$EntityToJson`. |
| `json_serializable` | `generate_for` | `lib/src/**`, `test/**` | Scopes JSON codec generation to `lib/src/**` and `test/**`. |
| `json_serializable` | `explicit_to_json` | `false` | Package-wide default is `false`, though `ZorphyGenerator` overrides this to `true` on the generated class annotation so nested `DashboardTile` and `TilePlacement` calls invoke `.toJson()` directly. |
| `json_serializable` | `include_if_null` | `false` | Omits map entries whose runtime value is `null` when `_$EntityToJson` builds the output `Map<String, dynamic>`. |
| `json_serializable` | `generic_argument_factories` | `true` | Permits generic type parameters to define custom `fromJson`/`toJson` factory arguments without raising build-time errors. |
| `source_gen:combining_builder` | `enabled` | `true` | Combines outputs from `zorphy` and `json_serializable` into unified `.zorphy.dart` and `.g.dart` part files. |

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20), [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L26-L32), [tile_placement.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.g.dart#L20-L26)

### How explicit_to_json and Nested Serialization Interact
A common point of confusion for beginners is why `build.yaml` sets `explicit_to_json: false` while the generated `.zorphy.dart` file contains `@JsonSerializable(explicitToJson: true, checked: true)`. This is an intentional layering between **global builder defaults** and **Zorphy's emitted class annotations**. If `explicit_to_json` remained `false`, `json_serializable` would emit `instance.tiles` and `instance.placement` as raw objects in `_$DashboardToJson` and `_$DashboardTileToJson` rather than calling `.toJson()` on them. By having `ZorphyGenerator` emit `@JsonSerializable(explicitToJson: true, checked: true)` directly above each generated concrete class, every nested `DashboardTile` inside `Dashboard.tiles` and every `TilePlacement` inside `DashboardTile.placement` is explicitly serialized via its own `toJson()` method.

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L14-L17), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L11-L32), [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L15-L31)

## The Three-File Companion Convention and Version Control Policy
Every generated entity in `packages/zuraffa_dashboard/lib/src/domain/entities/` follows a strict **three-file layout** co-located in its own subdirectory (`dashboard/`, `dashboard_tile/`, `tile_placement/`). Because the project's architectural mandate (Decision D3 in `research.md`) requires the package to pass `dart test`, `dart analyze`, and `dart pub publish --dry-run` directly from a cold clone without requiring a code-generation step, **all generated `.zorphy.dart` and `.g.dart` files are committed to Git** alongside the hand-written source files. Only transient build caches (`build/` and `.dart_tool/`) are ignored via `.gitignore` and excluded from static analysis in `analysis_options.yaml`.

Sources: [research.md](specs/001-v6-dashboard-migration/research.md#L36-L45), [plan.md](specs/001-v6-dashboard-migration/plan.md#L45-L50), [.gitignore](packages/zuraffa_dashboard/.gitignore#L1-L3), [analysis_options.yaml](packages/zuraffa_dashboard/analysis_options.yaml#L1-L5)

### File Roles Across the Three Entities
Each entity directory contains one hand-authored file and two generated companions linked via Dart `part` / `part of` directives. The hand-written file declares `part '<entity>.zorphy.dart';` and `part '<entity>.g.dart';`, imports `package:zorphy_annotation/zorphy_annotation.dart`, and defines `abstract class $<Entity>`. The table below summarizes the exact line counts and roles of all nine entity files in `lib/src/domain/entities/`.

| Entity | Hand-Written Source (`part` Owner) | Zorphy Companion (`.zorphy.dart`) | JSON Companion (`.g.dart`) |
|---|---|---|---|
| **Dashboard** | `dashboard.dart` (28 lines) | `dashboard.zorphy.dart` (341 lines) | `dashboard.g.dart` (33 lines) |
| **DashboardTile** | `dashboard_tile.dart` (31 lines) | `dashboard_tile.zorphy.dart` (384 lines) | `dashboard_tile.g.dart` (34 lines) |
| **TilePlacement** | `tile_placement.dart` (44 lines) | `tile_placement.zorphy.dart` (259 lines) | `tile_placement.g.dart` (27 lines) |

Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L1-L28), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L1-L11), [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L1-L8), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L1-L9)

## Anatomy of the Generated Companions
When `dart run build_runner build -d` executes against `build.yaml`, it produces two distinct companion files per entity with predictable headers, structure, and conventions. Recognizing these generated structures allows beginners to navigate the codebase confidently and understand what happens when an entity field is added or modified.

Sources: [tasks.md](specs/001-v6-dashboard-migration/tasks.md#L96-L99), [data-model.md](specs/001-v6-dashboard-migration/data-model.md#L1-L7)

### Inside `<entity>.zorphy.dart` (ZorphyGenerator Output)
Every `.zorphy.dart` file begins with three standard formatting and lint pragmas (`// dart format width=80`, `// ignore_for_file: UNNECESSARY_CAST`, `// ignore_for_file: type=lint`), attaches itself via `part of '<entity>.dart';`, and defines the concrete class (dropping the `$` prefix from `$Dashboard` to `Dashboard`). Beyond the constructor and `final` fields, `ZorphyGenerator` emits a standardized suite of members across all three entities: `fromJson` factory delegating to `_$<Entity>FromJson`, `copyWith` and `copyWithField`, `patchWith<Entity>`, `operator ==`, `hashCode`, `toString()`, `toJsonLean()`, `<Entity>PropertyHelpers` (such as `hasId` / `noId`), `<Entity>Serialization` (`toJson()`), `<Entity>$` enum, `<Entity>Patch`, `<Entity>Fields`, and `<Entity>CompareE`. Additionally, when an abstract class defines a static factory method like `TilePlacement.create(...)`, `ZorphyGenerator` mirrors it onto the concrete class as a factory that delegates back to `$TilePlacement.create(...)`.

Sources: [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L18-L42), [tile_placement.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.zorphy.dart#L1-L33), [dashboard.zorphy.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.zorphy.dart#L193-L341)

### Inside `<entity>.g.dart` (JsonSerializableGenerator Output)
Every `.g.dart` file starts with `// GENERATED CODE - DO NOT MODIFY BY HAND` and `part of '<entity>.dart';`. It contains exactly two top-level private functions consumed by the concrete class in `<entity>.zorphy.dart`: `_$<Entity>FromJson(Map<String, dynamic> json)`, which wraps field extraction in `$checkedCreate` and `$checkedConvert` to provide descriptive type-mismatch errors, and `_$<Entity>ToJson(<Entity> instance)`, which constructs the `Map<String, dynamic>` representation. Because `build.yaml` sets `include_if_null: false`, any field with a `null` value is omitted from the resulting map, and numeric fields in `TilePlacement` are decoded defensively via `(v as num).toInt()`.

Sources: [dashboard.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.g.dart#L1-L33), [tile_placement.g.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.g.dart#L1-L27)

## Step-by-Step Workflow: Regenerating Companions
When you modify a domain entity in `packages/zuraffa_dashboard/lib/src/domain/entities/`, you must re-run `build_runner` from the `packages/zuraffa_dashboard` directory so that the `.zorphy.dart` and `.g.dart` companions stay synchronized with your changes. Because the generated files are committed to the repository, regeneration followed by a Git commit of the updated companions is the standard workflow.

```mermaid
flowchart TD
    A["Edit abstract $<Entity> in lib/src/domain/entities/<entity>/<entity>.dart"] --> B["Run in packages/zuraffa_dashboard:<br/>dart run build_runner build -d<br/>(or --delete-conflicting-outputs)"]
    B --> C{"Build Succeeded?"}
    C -- "No" --> D["Check part directives & @Zorphy annotation<br/>Review stdout build errors"]
    D --> A
    C -- "Yes" --> E["Verify with dart analyze & dart test -j 2"]
    E --> F["Commit updated <entity>.dart,<br/><entity>.zorphy.dart, and <entity>.g.dart"]
```

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20), [plan.md](specs/001-v6-dashboard-migration/plan.md#L94-L99), [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L14-L21)

### Beginner Troubleshooting Reference
Because `build.yaml` scopes generation to `lib/src/**` and `test/**` and relies on `source_gen:combining_builder`, most build issues fall into one of four categories:

| Symptom / Scenario | Root Cause | Resolution |
|---|---|---|
| `Part '<entity>.zorphy.dart' of part '<entity>.dart' can't be used.` | Missing `part '<entity>.zorphy.dart';` and `part '<entity>.g.dart';` in `<entity>.dart`. | Add both `part` directives at the top of `<entity>.dart`. |
| Concrete class `Dashboard` is undefined in code or tests | Source file was added or modified, but `build_runner` has not been run yet. | Run `dart run build_runner build --delete-conflicting-outputs` inside `packages/zuraffa_dashboard`. |
| Analyzer complains about generated code or missing files in `build/` | Transient `.dart_tool/build` outputs are being scanned. | `build/**` and `example/**` are already excluded in `analysis_options.yaml`. |
| Entity placed outside `lib/src/**` is not generated | `build.yaml` restricts `generate_for` to `lib/src/**` and `test/**`. | Place domain entities under `lib/src/domain/entities/`. |

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L6-L13), [analysis_options.yaml](packages/zuraffa_dashboard/analysis_options.yaml#L1-L5), [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L1-L7)

## Where to Go Next
Now that you understand how `build.yaml` configures the `zorphy`, `json_serializable`, and `source_gen` builders and how their committed companions are structured, you can explore the domain types themselves in [Zorphy Entities: Dashboard, DashboardTile, and TilePlacement](10-zorphy-entities-dashboard-dashboardtile-and-tileplacement), examine the state-transition and patching mechanics in [Immutable State Management: copyWith, Patch, and JSON Serialization](11-immutable-state-management-copywith-patch-and-json-serialization), or see how the generated `toJson()` and `fromJson()` methods bridge into the storage layer in [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport).