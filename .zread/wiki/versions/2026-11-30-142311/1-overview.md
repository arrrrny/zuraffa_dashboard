Welcome to **zuraffa_dashboard** — a typed, persistence-backed dashboard layout engine for the [Zuraffa](https://pub.dev/packages/zuraffa) ecosystem. This page is your map of the whole project: what it does, how its pieces fit together, and the order in which to read the rest of the documentation. If you are brand new to the codebase, read this page first, then follow the guided path at the bottom.

Sources: [README.md](README.md#L14-L34), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L1-L20)

## What This Project Is

At its core, zuraffa_dashboard lets an app declare **dashboards** (named boards), fill them with **tiles** (cards placed on a grid), and **persist** those layouts to the device. It is built "clean architecture end to end": domain entities flow through datasources and repositories, business rules live in use cases, and a single `DashboardService` facade ties everything together behind one GetIt registration call. The whole thing is a **federated Flutter plugin** — a pure-Dart core plus native sibling packages for Android, iOS, and macOS that store layouts in platform preferences.

The design goal is graceful degradation: depending only on the core keeps layouts in memory for the process lifetime, and adding any one native package switches persistence to on-device storage at app start with **no host code changes**. This makes the package trivially testable without a platform while remaining production-ready on real devices.

Sources: [README.md](README.md#L36-L62), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L41)

## Architecture at a Glance

The diagram below shows the two persistence paths that make the plugin "federated." Your app always talks to `DashboardService`. Behind it, a `DashboardPort` decides where layouts live: the pure-Dart `InMemoryDashboardAdapter` by default, or a `MethodChannelDashboardAdapter` (installed by a native package) that crosses a MethodChannel to Kotlin/Swift.

```mermaid
flowchart TD
    App["Your Flutter App"] --> Service["DashboardService (facade)"]
    Service --> UseCases["9 Use Cases<br/>(create, add, move, resize, reset…)"]
    UseCases --> Repo["DashboardRepository<br/>(DataDashboardRepository)"]
    Repo --> DS["DashboardDataSource<br/>(InMemory + Store)"]

    Service --> Port["DashboardPort (contract)"]
    Port -->|default, pure Dart| Mem["InMemoryDashboardAdapter"]
    Port -->|native package installed| MCA["MethodChannelDashboardAdapter"]
    MCA -->|MethodChannel 'zuraffa_dashboard'| PI["ZuraffaDashboardPlatform"]
    PI --> Android["android: SharedPreferences"]
    PI --> iOS["ios: NSUserDefaults"]
    PI --> MacOS["macos: NSUserDefaults"]

    GetIt["GetIt (DI container)"] -.registers.-> Service
```

Two things to notice: the **left column** (use cases → repository → datasource) is the in-memory domain state that lives for the process, while the **right column** (port → adapter → platform) is the durable layout persistence. The `registerDashboardDependencies` function wires both columns into GetIt in one call.

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L15-L103), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L105), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L9-L23)

## The Five Federated Packages

The repository is a monorepo of five packages plus an example app. Each package has one job, and they stack in dependency order.

| Package | Layer | Responsibility |
| --- | --- | --- |
| `zuraffa_dashboard` | App-facing core (pure Dart) | Entities, repository, use cases, `DashboardService`, DI |
| `zuraffa_dashboard_platform_interface` | Native contract | MethodChannel protocol + safe default platform instance |
| `zuraffa_dashboard_android` | Native impl | Android persistence via SharedPreferences |
| `zuraffa_dashboard_ios` | Native impl | iOS persistence via NSUserDefaults |
| `zuraffa_dashboard_macos` | Native impl | macOS persistence via NSUserDefaults |

The core package deliberately has **no Flutter dependency** — it is pure Dart — which is why the domain layer tests without any platform. The platform-interface package is the only one that pulls in Flutter, because it defines the MethodChannel contract.

Sources: [README.md](README.md#L26-L34), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L1-L12), [pubspec.yaml](packages/zuraffa_dashboard_platform_interface/pubspec.yaml#L1-L17)

## Clean Architecture Layers

The core package is organized into four concentric layers, each with a single responsibility. This separation is what lets you swap the datasource or the persistence adapter without touching business rules.

| Layer | Location | Key Types | Role |
| --- | --- | --- | --- |
| Domain – entities | `lib/src/domain/entities` | `Dashboard`, `DashboardTile`, `TilePlacement` | Typed data model (Zorphy-generated) |
| Domain – contracts | `lib/src/domain` | `DashboardPort`, `DashboardRepository` | Technology-agnostic interfaces |
| Domain – use cases | `lib/src/domain/usecases/dashboard` | 9 use cases | All business logic |
| Data | `lib/src/data` | `DataDashboardRepository`, `InMemoryDashboardAdapter`, store | Persistence + in-memory state |
| Application | `lib/src/dashboard_service.dart`, `lib/src/di` | `DashboardService`, `registerDashboardDependencies` | Facade + wiring |

Entities are declared as Zorphy `@Zorphy` classes (`Dashboard`, `DashboardTile`, `TilePlacement`), which the build runner turns into immutable classes with `copyWith`, `toJson`/`fromJson`, and comparison support. `TilePlacement` even guards its own construction — rows/columns must be `>= 0` and spans `>= 1`.

Sources: [dashboard.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard/dashboard.dart#L8-L27), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L6-L42), [dashboard_tile.dart](packages/zuraffa_dashboard/lib/src/domain/entities/dashboard_tile/dashboard_tile.dart#L8-L30)

## The DashboardService Facade

`DashboardService` is the one class most apps touch. It exposes ten async methods — create, list, get, save, addTile, removeTile, moveTile, resizeTile, reset, and a diagnostics `layouts()` — each delegating to a use case. You resolve it from GetIt after registration, then call it directly.

```dart
final getIt = GetIt.instance;
registerDashboardDependencies(getIt);

final dashboards = getIt<DashboardService>();
final board = await dashboards.create(
  id: 'main', title: 'Main', owner: currentUser.id,
);
await dashboards.addTile(
  board.id,
  DashboardTile(
    id: 'tile.sales', type: 'chart.sales', title: 'Sales',
    placement: TilePlacement(row: 0, column: 0, rowSpan: 1, colSpan: 2),
  ),
);
```

The example app demonstrates the full lifecycle: it bootstraps a board from persisted layouts (or seeds a default template on first run), then wires drag-to-move, add, remove, and reset actions to service calls.

Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L103), [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L72-L105)

## Typed Errors and Forward Compatibility

Two robustness features are worth knowing up front. First, failures are **typed exceptions** (`DashboardNotFoundException`, `TileNotFoundException`, `DuplicateTileException`, `DuplicateDashboardException`) that subclass Zuraffa's `ZuraffaPlatformException` and carry stable string codes, so you can catch either the class or match on `code`. Second, the wire layer is **forward-compatible**: when the native adapter decodes tiles from a newer SDK with unknown shapes, it skips the unreadable entries instead of crashing the host.

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L1-L42), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L47-L74)

## Project Structure

```
zuraffa_dashboard/
├── packages/
│   ├── zuraffa_dashboard/                 # core (pure Dart) + example app
│   │   ├── lib/src/{domain,data,di, dashboard_service.dart}
│   │   └── example/                        # runnable Flutter demo
│   ├── zuraffa_dashboard_platform_interface/  # MethodChannel contract
│   ├── zuraffa_dashboard_android/         # SharedPreferences impl
│   ├── zuraffa_dashboard_ios/             # NSUserDefaults impl
│   └── zuraffa_dashboard_macos/           # NSUserDefaults impl
├── scripts/                               # prepare → publish → push pipeline
├── specs/001-v6-dashboard-migration/      # spec-kit feature spec (TDD)
├── PUBLISH.md                             # release workflow
└── README.md / AGENTS.md / CHANGELOG.md
```

The project was built spec-first: the `specs/` directory holds the feature specification, data model, plan, and tasks that drove the implementation, and the code carries `FR-xxx` requirement tags linking back to it.

Sources: [README.md](README.md#L64-L71), [spec.md](specs/001-v6-dashboard-migration/spec.md#L59-L98)

## Where to Go Next

Follow this reading path through the catalog — it moves from setup, to core usage, to deep internals:

1. [Quick Start](2-quick-start) — the fastest path to a running dashboard.
2. [Monorepo Structure and Federated Package Overview](3-monorepo-structure-and-federated-package-overview) — how the five packages relate.
3. [Setting Up the Core Package and Running the Example App](4-setting-up-the-core-package-and-running-the-example-app) — get the demo running.
4. [Enabling Native Persistence Across Android, iOS, and macOS](5-enabling-native-persistence-across-android-ios-and-macos) — turn on on-device storage.
5. [Creating Dashboards and Managing Tiles via DashboardService](6-creating-dashboards-and-managing-tiles-via-dashboardservice) — the main API you will use daily.
6. [Building Interactive Dashboard Grids in Flutter](7-building-interactive-dashboard-grids-in-flutter) — render and interact with tiles.
7. [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens) — robust error handling.

When you are ready for the internals, continue into **Deep Dive**, starting with [Architectural Overview and Zuraffa v6 Ecosystem Integration](9-architectural-overview-and-zuraffa-v6-ecosystem-integration).