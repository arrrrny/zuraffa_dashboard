This page takes you from an empty Flutter app to a **persisted, mutable dashboard** in under ten minutes. You will register the dependency container, create a board, add and move tiles, and verify the layout survives a reload. Everything shown here is the exact journey the shipped example app runs, so if a snippet fails, the repository's own test suite fails first.

Sources: [README.md](README.md#L36-L62), [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L46-L51)

## What You Are Building

`zuraffa_dashboard` is a **federated plugin family** with a pure-Dart core. The core knows nothing about Android or iOS; it talks to a `DashboardPort` abstraction. When no platform package is present, the port defaults to an in-memory adapter and your layout lives for the process lifetime. The moment you add `zuraffa_dashboard_android`, `_ios`, or `_macos`, that package's `registerWith()` installs a real port factory and persistence switches to native preferences **without touching your host code**.

```mermaid
flowchart TD
    A["Your app: main()"] --> B["registerDashboardDependencies(getIt)"]
    B --> C{"Platform package present?"}
    C -- "No (pure Dart / test)" --> D["InMemoryDashboardAdapter<br/>layout lives for process lifetime"]
    C -- "Yes (android/ios/macos)" --> E["MethodChannelDashboardAdapter<br/>SharedPreferences / NSUserDefaults"]
    D --> F["DashboardService facade"]
    E --> F
    F --> G["create / addTile / moveTile / save / reset"]
    G --> H["layouts() reads back what was persisted"]
```

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L41), [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L1-L12)

## Prerequisites

| Requirement | Version | Why it matters |
| --- | --- | --- |
| Dart SDK | `^3.11.0` | Core package constraint; records/patterns are used in the example |
| Flutter | `>=3.41.0` | Required by the federated platform packages |
| `get_it` | `^9.2.1` | Resolves `DashboardService` from the container |
| `zuraffa` | `^7.6.1` | Provides `GetIt`, `ZuraffaPlatformException`, and the datasource base |

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L6-L12), [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L8-L25), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L31-L47)

## Step 1 — Add the Dependency

The five packages are versioned together (`7.6.1`) but the root table shows no pub.dev publication yet, so the reliable path today is a **path dependency** inside a monorepo checkout, or a `pubspec_overrides.yaml` for local development. The platform packages deliberately avoid path stanzas in their published manifests, because `pub` does not strip overrides from archives.

```yaml
dependencies:
  flutter:
    sdk: flutter
  get_it: ^9.2.1
  zuraffa: ^7.6.1
  zuraffa_dashboard: ^7.6.1
  # Add exactly one (or more) to enable native persistence:
  zuraffa_dashboard_android: ^7.6.1
  zuraffa_dashboard_ios: ^7.6.1
  zuraffa_dashboard_macos: ^7.6.1
```

Then run `flutter pub get`. Because the platform packages declare `dartPluginClass` entries, Flutter calls their `registerWith()` at app start — you never call it yourself.

Sources: [README.md](README.md#L26-L34), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L41-L47), [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L12-L33)

## Step 2 — Register the Stack

One call wires the port, the datasource, the repository, all nine use cases, and the `DashboardService` facade as lazy singletons. You can override any layer by passing `port:`, `repository:`, or `dataSource:` — that is how tests inject fakes.

```dart
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';

final getIt = GetIt.instance;
registerDashboardDependencies(getIt);

final dashboards = getIt<DashboardService>();
```

Prefer `GetIt.asNewInstance()` in tests so a fresh container does not collide with the application's global instance.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L43-L105), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L15-L22), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L11-L14)

## Step 3 — Create a Board and Add Tiles

`DashboardTile` and `TilePlacement` are generated immutable value objects. Use `TilePlacement.create(...)` rather than the raw constructor: it guards `row`/`column >= 0` and `rowSpan`/`colSpan >= 1`, which is the difference between a clear `ArgumentError` and a corrupt grid.

```dart
final board = await dashboards.create(
  id: 'main', title: 'Main', owner: currentUser.id,
);

await dashboards.addTile(
  board.id,
  DashboardTile(
    id: 'tile.sales',
    type: 'chart.sales',
    title: 'Sales',
    placement: TilePlacement(row: 0, column: 0, rowSpan: 1, colSpan: 2),
  ),
);
```

| Parameter | Type | Meaning |
| --- | --- | --- |
| `id` | `String` | Unique within the dashboard; duplicates raise `DuplicateTileException` |
| `type` | `String` | Discriminator your UI switches on, e.g. `stat`, `chart.bar`, `list` |
| `title` | `String` | Display name |
| `placement` | `TilePlacement` | Zero-based grid position plus span |
| `enabled` | `bool` | `false` renders the tile as a placeholder |
| `config` | `Map<String, Object?>` | Opaque JSON-encodable payload, free-form per tile type |

Sources: [README.md](README.md#L38-L57), [dashboard_tile.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L11-L28), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L13-L40)

## Step 4 — Mutate, Save, and Read Back

Every mutating call returns a **new** `Dashboard`; nothing is mutated in place. Persist by handing the returned board to `save()`, then confirm with `layouts()`, which mirrors the port's snapshot.

```dart
var updated = await dashboards.moveTile(board.id, 'tile.sales', row: 1, column: 1);
await dashboards.save(updated);

final layouts = await dashboards.layouts();   // {'main': [ ...one tile at row 1... ]}
```

| Method | Returns | Notes |
| --- | --- | --- |
| `create(id, title, owner)` | `Future<Dashboard>` | Empty board, persisted immediately |
| `list(owner)` | `Future<List<Dashboard>>` | Boards scoped to an owner |
| `get(id)` | `Future<Dashboard>` | Throws `DashboardNotFoundException` when absent |
| `addTile` / `removeTile` | `Future<Dashboard>` | `TileNotFoundException` / `DuplicateTileException` |
| `moveTile` / `resizeTile` | `Future<Dashboard>` | Grid mutation, validated placement |
| `save(dashboard)` | `Future<void>` | Repository + port write |
| `reset(id)` | `Future<Dashboard>` | Restores the owner's `isDefault` template |
| `layouts()` | `Future<Map<String, List<DashboardTile>>>` | Diagnostics / reload path |

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L103), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L16-L45)

## Step 5 — Handle Errors Explicitly

All failures are typed subclasses of Zuraffa's platform exception carrying stable wire codes, so you may catch either the class or match on `code`. The example's bootstrap shows the idiomatic first-run pattern: attempt `get`, fall back to `create` plus seeding, and swallow duplicates idempotently.

```dart
try {
  return await dashboards.get(kBoardId);
} on DashboardNotFoundException {
  final board = await dashboards.create(id: kBoardId, title: 'Sales Dashboard', owner: kOwner);
  for (final tile in defaultTemplateTiles) {
    try { await dashboards.addTile(board.id, tile); }
    on DuplicateTileException { /* already present */ }
  }
  return board;
}
```

| Exception | Code |
| --- | --- |
| `DashboardNotFoundException` | `dashboard_not_found` |
| `TileNotFoundException` | `tile_not_found` |
| `DuplicateTileException` | `duplicate_tile` |
| `DuplicateDashboardException` | `duplicate_dashboard` |

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L7-L42), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L83-L105)

## Step 6 — Run and Verify

```bash
cd packages/zuraffa_dashboard && dart pub get && dart test && dart analyze
cd ../zuraffa_dashboard/example && flutter pub get && flutter test
```

The example test asserts the full journey — create, add, move, save — and that the saved layout reads back with the tile at row 1, then pumps the real widget tree and expects the board key to render.

Sources: [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L14-L30), [dashboard_flow_test.dart](packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart#L38-L51)

## Minimal Host Layout

```
your_app/
├── lib/
│   ├── main.dart            # registerDashboardDependencies + runApp
│   └── dashboard_grid.dart  # renders tiles, wires onMove / onRemove
├── test/
│   └── dashboard_flow_test.dart
└── pubspec.yaml             # core + one platform sibling
```

Sources: [example tree](packages/zuraffa_dashboard/example/lib), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L1-L10)

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| Layout vanishes on restart | No platform package in `pubspec.yaml` | Add `_android` / `_ios` / `_macos` |
| `UnimplementedError` from the channel | Platform interface default instance in use | Confirm the sibling package is a direct dependency |
| `ArgumentError.value` on placement | Raw `TilePlacement(...)` used | Switch to `TilePlacement.create(...)` |
| Duplicate id on re-seed | Seeder re-runs | Catch `DuplicateTileException` as the example does |
| `xml` version conflict | Transitive `minio` pulling xml 6.x | Keep `dependency_overrides: xml: 7.1.0` |

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L37-L41), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L55-L72), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L30-L33)

## Where to Go Next

Continue in catalog order: [Monorepo Structure and Federated Package Overview](3-monorepo-structure-and-federated-package-overview) explains why five packages exist, then [Setting Up the Core Package and Running the Example App](4-setting-up-the-core-package-and-running-the-example-app) walks the pure-Dart path, and [Enabling Native Persistence Across Android, iOS, and macOS](5-enabling-native-persistence-across-android-ios-and-macos) turns persistence on. For the API surface in depth, read [Creating Dashboards and Managing Tiles via DashboardService](6-creating-dashboards-and-managing-tiles-via-dashboardservice) and [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens). Architecture context lives in [Architectural Overview and Zuraffa v6 Ecosystem Integration](9-architectural-overview-and-zuraffa-v6-ecosystem-integration).