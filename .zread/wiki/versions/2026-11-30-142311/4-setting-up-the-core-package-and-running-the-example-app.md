This page is the hands-on entry point to the `zuraffa_dashboard` monorepo. It walks a first-time developer through everything required to stand up the **app-facing core package** (`packages/zuraffa_dashboard`), generate its code, wire the service through dependency injection, and launch the bundled **example app** that exercises the full dashboard journey. By the end you will have a running, interactive dashboard grid on your machine and a green test suite proving the create → add → move → save → reload flow. The scope here is deliberately narrow: package setup and the example host. For the surrounding federated architecture, see [Monorepo Structure and Federated Package Overview](3-monorepo-structure-and-federated-package-overview); for real on-device persistence, see [Enabling Native Persistence Across Android, iOS, and macOS](5-enabling-native-persistence-across-android-ios-and-macos).

## Prerequisites and Toolchain

The core package is **pure Dart**, so the minimum bar is a Dart SDK, while the example app is a **Flutter** application and needs the Flutter toolchain. The repository's own quickstart pins the expected versions precisely, and the package manifests echo them. The core `pubspec.yaml` declares `sdk: ^3.11.0`, while the example's `pubspec.yaml` requires the slightly newer `sdk: ^3.13.3` because it pulls in Flutter and `get_it`. Confirm your environment before proceeding — a mismatched SDK is the single most common first-run failure.

Sources: [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L1-L4), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L6-L7), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L22-L24)

| Tool | Required Version | Used By | Verify With |
| --- | --- | --- | --- |
| Dart SDK | `^3.11.0` (core) | Core package, codegen, tests | `dart --version` |
| Flutter | `3.41+` (bundles Dart `^3.13.3`) | Example app, `flutter test` | `flutter --version` |
| `build_runner` | `^2.16.0` (dev dep) | JSON + Zorphy code generation | resolved via `dart pub get` |

Sources: [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L3-L4), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L14-L19), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L31-L48)

## Core Package Anatomy

Before installing anything, it helps to see how the core package is laid out, because the setup steps map directly onto this structure. The `lib/` directory is a clean-architecture stack — a single public barrel file re-exports the entities, repository, use cases, service facade, and the DI wiring — while `build.yaml` at the package root configures the code generators that produce the immutable-state companions. The `example/` directory is a self-contained Flutter app with its own `pubspec.yaml`, `lib/`, and platform folders (`android/`, `ios/`, `macos/`).

Sources: [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L1-L46), [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20)

```
packages/zuraffa_dashboard/
├── pubspec.yaml            # core deps: zuraffa, json_annotation, zorphy_annotation
├── build.yaml              # zorphy + json_serializable + combining_builder targets
├── analysis_options.yaml   # excludes build/ and example/ from analysis
├── lib/
│   ├── zuraffa_dashboard.dart   # public barrel (exports the whole surface)
│   └── src/
│       ├── dashboard_service.dart    # DashboardService facade
│       ├── di/dashboard_di.dart      # registerDashboardDependencies()
│       ├── data/…                    # datasources, store, repository, adapter
│       └── domain/…                  # entities, use cases, port, errors
├── test/                   # dashboard_test.dart, usecases_test.dart
└── example/                # Flutter host app (own pubspec + lib + platforms)
    ├── lib/main.dart            # bootstrap() + DashboardExampleApp
    ├── lib/dashboard_grid.dart  # DashboardGrid widget
    ├── test/dashboard_flow_test.dart
    └── android/ ios/ macos/
```

Sources: [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L22-L44), [analysis_options.yaml](packages/zuraffa_dashboard/analysis_options.yaml#L1-L5)

## Step 1 — Install Dependencies and Generate Code

The core package depends on three runtime libraries and a set of dev tools. `zuraffa` supplies the framework base (including the re-exported `GetIt`), while `json_annotation` and `zorphy_annotation` are the source annotations that the code generators read. Because the domain entities are annotated for JSON serialization and Zorphy immutable-state generation, you must run `build_runner` after fetching packages so the `.g.dart` companions exist before analysis or tests run.

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L9-L19), [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20)

```bash
cd packages/zuraffa_dashboard
dart pub get
dart run build_runner build --delete-conflicting-outputs
```

The `build.yaml` file is what makes this a two-generator pipeline: the `zorphy:zorphy` builder produces the immutable entity companions, `json_serializable` produces the `toJson`/`fromJson` codecs (configured with `explicit_to_json: false`, `include_if_null: false`, and `generic_argument_factories: true`), and `source_gen:combining_builder` merges the outputs. Both generators target `lib/src/**` and `test/**`, so generated files never leak into the example app.

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20)

## Step 2 — Bootstrap the Service in Three Calls

Everything the app does flows through a single facade, `DashboardService`, and the entire wiring is a **three-call bootstrap** that the package's own documentation treats as the canonical entry. First you obtain the `GetIt` singleton (re-exported directly from `zuraffa`, so you do not import `get_it` yourself in core-only code), then you call `registerDashboardDependencies(getIt)` to register the port, datasource, repository, all nine use cases, and the service as lazy singletons, and finally you resolve `getIt<DashboardService>()`. The diagram below traces that resolution path through the container.

Sources: [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L15-L22), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L104)

```mermaid
flowchart TD
    A["GetIt.instance"] --> B["registerDashboardDependencies(getIt)"]
    B --> C["DashboardPort<br/>(platform or InMemory default)"]
    B --> D["DashboardDataSource<br/>(InMemory store)"]
    D --> E["DashboardRepository<br/>(DataDashboardRepository)"]
    C --> F["9 Use Cases<br/>(create, get, save, addTile…)"]
    E --> F
    F --> G["DashboardService facade"]
    C --> G
    E --> G
    G --> H["getIt&lt;DashboardService&gt;()"]
```

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L56-L104)

```dart
final getIt = GetIt.instance;
registerDashboardDependencies(getIt);
final dashboards = getIt<DashboardService>();
```

The registration function accepts optional `port`, `repository`, and `dataSource` overrides, but if you pass nothing it wires the sensible defaults: an `InMemoryDashboardAdapter` behind the port and an in-memory datasource/store. This is exactly why the core "tests without a platform" — a theme you will see confirmed in the next section and expanded in [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration).

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L37-L63)

## Step 3 — Run the Example App

The example is a real Flutter host, not a widget test harness. Its `main()` performs the same bootstrap, then calls a `bootstrap()` helper that restores the persisted board or seeds a default six-tile template on first run, and finally launches `DashboardExampleApp`. Launch it from the example directory with a device or emulator attached.

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L72-L105), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L14-L70)

```bash
cd packages/zuraffa_dashboard/example
flutter pub get
flutter run          # pick a device: macOS, iOS, Android, or Chrome
```

The `bootstrap()` routine is worth reading closely because it demonstrates the intended usage pattern end to end: it calls `layouts()` to read persisted tiles through the port, tries `get(kBoardId)`, and on a `DashboardNotFoundException` it creates the board, adds each template tile (swallowing `DuplicateTileException` for idempotency), and `save()`s the result. Those typed exceptions are the package's error contract, covered fully in [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens).

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L83-L105)

| Action | UI Trigger | Service Call | Effect |
| --- | --- | --- | --- |
| Add tile | Extended FAB "Add tile" | `addTile` | Appends a tile at the first free cell |
| Move / swap | Long-press drag onto another tile | `moveTile` (×2) | Swaps the two tiles' anchor cells |
| Remove | Tile close icon | `removeTile` | Deletes the tile from the board |
| Reset | App-bar restart icon | `reset` | Restores the owner's default template |
| Persist | After every mutation | `save` | Writes through repository + port |

Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L159-L215), [dashboard_grid.dart](packages/zuraffa_dashboard/example/lib/dashboard_grid.dart#L52-L84)

## Step 4 — Verify with the Test Suite

You do not need a device to prove the setup is correct. The example ships a widget test that runs the **exact same journey** `main()` runs — create, add, move, save — against a fresh `GetIt` instance and the plugin's default port, then renders `DashboardExampleApp` and asserts the board appears. Running `flutter test` in the example directory is the fastest confidence check, while `dart test` and `dart analyze` in the core package validate the library itself.

Sources: [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L9-L51), [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L14-L21)

```bash
# Core package: entities, repository, use cases, service
cd packages/zuraffa_dashboard && dart pub get && dart test && dart analyze

# Example host: the documented journey in a real widget tree
cd packages/zuraffa_dashboard/example && flutter test
```

Sources: [README.md](README.md#L73-L80), [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L46-L52)

## Troubleshooting

| Symptom | Likely Cause | Resolution |
| --- | --- | --- |
| `flutter: command not found` | Flutter not on PATH | Install Flutter 3.41+ and add it to PATH |
| Generated `.g.dart` missing / analyze errors | Codegen not run | `dart run build_runner build --delete-conflicting-outputs` |
| SDK constraint not satisfied | Dart too old for example | Use Dart `^3.13.3` (bundled with Flutter 3.41+) |
| `xml` version conflict | Transitive minio pulls xml 6.x | Keep the pinned `dependency_overrides: xml: 7.1.0` |
| Board resets every launch | No native platform package added | Expected in-memory behavior — see next page |

Sources: [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L3-L4), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L30-L33), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L8-L11)

## Where to Go Next

With the core package running and the example app green, you have a working mental model of the bootstrap and the service surface. Continue in this order to build depth: [Enabling Native Persistence Across Android, iOS, and macOS](5-enabling-native-persistence-across-android-ios-and-macos) to make layouts survive restarts, then [Creating Dashboards and Managing Tiles via DashboardService](6-creating-dashboards-and-managing-tiles-via-dashboardservice) for the full API tour, [Building Interactive Dashboard Grids in Flutter](7-building-interactive-dashboard-grids-in-flutter) to understand the `DashboardGrid` widget you just ran, and [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens) to master the exception contract the bootstrap already relies on.