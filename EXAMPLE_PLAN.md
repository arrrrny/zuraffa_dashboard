---
schema_version: 1
repo: arrrrny/zuraffa_dashboard
layout: federated-plugin
primary_package: zuraffa_dashboard@8.0.0-dev.66
generated_from_commit: 3dcd24d
existing_example_status: partial
packages:
  - name: zuraffa_dashboard
    path: packages/zuraffa_dashboard
    kind: flutter
    example_dir: packages/zuraffa_dashboard/example
    entrypoint: packages/zuraffa_dashboard/example/lib/main.dart
  - name: zuraffa_dashboard_platform_interface
    path: packages/zuraffa_dashboard_platform_interface
    kind: dart
    example_dir: packages/zuraffa_dashboard_platform_interface/example
    entrypoint: packages/zuraffa_dashboard_platform_interface/example/bin/zuraffa_dashboard_platform_interface_example.dart
  - name: zuraffa_dashboard_android
    path: packages/zuraffa_dashboard_android
    kind: flutter
    example_dir: packages/zuraffa_dashboard_android/example
    entrypoint: packages/zuraffa_dashboard_android/example/lib/main.dart
  - name: zuraffa_dashboard_ios
    path: packages/zuraffa_dashboard_ios
    kind: flutter
    example_dir: packages/zuraffa_dashboard_ios/example
    entrypoint: packages/zuraffa_dashboard_ios/example/lib/main.dart
  - name: zuraffa_dashboard_macos
    path: packages/zuraffa_dashboard_macos
    kind: flutter
    example_dir: packages/zuraffa_dashboard_macos/example
    entrypoint: packages/zuraffa_dashboard_macos/example/lib/main.dart
total_requirements: 12
---

# Example Plan — zuraffa_dashboard

## 1. Package Mission, Ecosystem Role & Repo Rules

- **Mission**: Typed, persistence-backed dashboard layouts for the Zuraffa ecosystem providing entities (`Dashboard`, `DashboardTile`, `TilePlacement`), command intents with wire codecs, datasources/repositories, 9 use cases, a `DashboardService` facade composed by `DashboardModule`, and federated Android/iOS/macOS preference-backed adapters.
- **Ecosystem role**: Federated Flutter plugin family built on `zuraffa_core` (v8 kernel), `zorphy`, and `zorphy_annotation`. Ships mono-versioned at `8.0.0-dev.66` in a single Dart pub workspace (`resolution: workspace` across all 5 packages and the app-facing example).
- **Package & barrel inventory**:
  - `zuraffa_dashboard` (`packages/zuraffa_dashboard`) — barrel `zuraffa_dashboard.dart` (93 symbols: 43 primary, 50 Zorphy companions across 12 parent archetypes).
  - `zuraffa_dashboard_platform_interface` (`packages/zuraffa_dashboard_platform_interface`) — barrel `zuraffa_dashboard_platform_interface.dart` (8 primary symbols).
  - `zuraffa_dashboard_android` (`packages/zuraffa_dashboard_android`) — barrel `zuraffa_dashboard_android.dart` (1 primary symbol: `ZuraffaDashboardAndroid`).
  - `zuraffa_dashboard_ios` (`packages/zuraffa_dashboard_ios`) — barrel `zuraffa_dashboard_ios.dart` (1 primary symbol: `ZuraffaDashboardIOS`).
  - `zuraffa_dashboard_macos` (`packages/zuraffa_dashboard_macos`) — barrel `zuraffa_dashboard_macos.dart` (1 primary symbol: `ZuraffaDashboardMacos`).
  - No CLI executables (`bin/` is empty across all packages).
- **Mandatory repo rules** (from `AGENTS.md` and `~/.agents/AGENTS.md`):
  - Zorphy/zfa CLI generation rule: never hand-write `$Entity` specs or hand-edit `*.zorphy.dart` parts (`dashboard.zorphy.dart`, `dashboard_tile.zorphy.dart`, `tile_placement.zorphy.dart`, `dashboard_intents.zorphy.dart`).
  - Misfire rule: stop immediately on any failure, file an issue (`arrrrny/zuraffa` for framework misfires, `arrrrny/zuraffa_dashboard` for repo misfires), apply a minimal documented workaround linking the issue, and continue.
  - Guarded `Result`-returning APIs only (`ZfaPlatformCallGuard`); cancelled or expired `ZfaContext` must return `Err(AppFailure)`.
  - Test concurrency cap: `flutter test --concurrency=2` and `dart test -j 2`.
  - Spelling rule: GitHub owner is `arrrrny` (exactly four `r`s).

## 2. Current Example Audit & Pub.dev Compliance Gap

The app-facing package has a substantial 722-line Flutter example (`lib/dashboard_grid.dart`, `lib/main.dart`, `test/dashboard_flow_test.dart`), while the workspace root and all 4 sibling packages have only `README.md` stubs with 0 Dart files and no `pubspec.yaml`.

| Check | Current State | Required Target | Gap? |
| ----- | ------------- | --------------- | ---- |
| Example directory location | `packages/zuraffa_dashboard/example/` exists; root `example/` and 4 sibling `example/` dirs contain only `README.md` | Pub.dev-discoverable runnable `example/` inside each publishable package | Yes |
| `example/pubspec.yaml` | Present in `packages/zuraffa_dashboard/example/` (`name: example`, `publish_to: 'none'`, `resolution: workspace`, hosted caret constraints instead of `path:` deps, stale `zuraffa_core: ^8.0.0-dev.51` vs `8.0.0-dev.66`); missing in all 4 siblings | `publish_to: none` + consistent `zuraffa_core` constraint + workspace/local path resolution documented clearly | Yes |
| `example/README.md` | `packages/zuraffa_dashboard/example/README.md` is unmodified Flutter boilerplate (`# example / A new Flutter project.`) | Full feature x surface x assertion table + run commands | Yes |
| Entrypoint (`lib/main.dart` or `bin/<pkg>_example.dart`) | `packages/zuraffa_dashboard/example/lib/main.dart` (343 lines) + `lib/dashboard_grid.dart` + `test/dashboard_flow_test.dart` (722 lines total); 0 Dart lines in all 4 siblings | Self-verifying runnable demo exiting non-zero on failure for every package | Yes |
| Headless verification test (Flutter/plugins) | `packages/zuraffa_dashboard/example/test/dashboard_flow_test.dart` covers 6/43 primary symbols; missing `example/test/example_verification_test.dart` | `example/test/example_verification_test.dart` passing under `flutter test --concurrency=2` | Yes |
| Primary API coverage | 6 / 54 primary symbols covered across all 5 packages (6 / 43 in `zuraffa_dashboard`, 0 / 11 across siblings) | 100% of primary runtime, intent, wire-codec, use-case, adapter, and platform symbols | Yes |

### Federated Sibling Coverage Status

| Publishable Package | Path | `example_dir` | Current Files | Covered / Primary | Verification Mode |
| ------------------- | ---- | ------------- | ------------- | ----------------- | ----------------- |
| `zuraffa_dashboard` | `packages/zuraffa_dashboard` | `packages/zuraffa_dashboard/example` | `pubspec.yaml`, boilerplate `README.md`, 3 Dart files (722 lines) | 6 / 43 | `flutter test --concurrency=2` |
| `zuraffa_dashboard_platform_interface` | `packages/zuraffa_dashboard_platform_interface` | `packages/zuraffa_dashboard_platform_interface/example` | `README.md` only | 0 / 8 | Pure-Dart `dart run` with fake `DashboardChannelInvoke` |
| `zuraffa_dashboard_android` | `packages/zuraffa_dashboard_android` | `packages/zuraffa_dashboard_android/example` | `README.md` only | 0 / 1 | `flutter test --concurrency=2` with `TestDefaultBinaryMessengerBinding` |
| `zuraffa_dashboard_ios` | `packages/zuraffa_dashboard_ios` | `packages/zuraffa_dashboard_ios/example` | `README.md` only | 0 / 1 | `flutter test --concurrency=2` with `TestDefaultBinaryMessengerBinding` |
| `zuraffa_dashboard_macos` | `packages/zuraffa_dashboard_macos` | `packages/zuraffa_dashboard_macos/example` | `README.md` only | 0 / 1 | `flutter test --concurrency=2` with `TestDefaultBinaryMessengerBinding` |

### Already Covered vs Missing in `packages/zuraffa_dashboard/example`

- **Already covered** (6 primary symbols): `Dashboard`, `DashboardTile`, `TilePlacement`, `DashboardFailureCodes`, `DashboardModule`, `DashboardService`.
- **Missing** (37 primary symbols in `zuraffa_dashboard`): `DashboardPort`, `DashboardFailures`, all 9 command intents (`CreateDashboardIntent`, `ListDashboardsIntent`, `GetDashboardIntent`, `SaveDashboardIntent`, `AddTileIntent`, `RemoveTileIntent`, `MoveTileIntent`, `ResizeTileIntent`, `ResetDashboardIntent`), all 9 `*WireCodecs` tables, `DashboardRepository`, `DashboardResultUnwrap`, `ZorphyBoundaryUnwrap`, all 9 `*UseCase` classes, `dashboardPorts`, `InMemoryDashboardAdapter`, `MethodChannelDashboardAdapter`, `InMemoryDashboardStore`, `InMemoryDashboardDataSource`.
- **Missing** (11 primary symbols across siblings): all 8 symbols in `zuraffa_dashboard_platform_interface` plus `ZuraffaDashboardAndroid`, `ZuraffaDashboardIOS`, and `ZuraffaDashboardMacos`.

## 3. Execution & Verification Harness

```bash
# 1. Resolve workspace dependencies from repo root
flutter pub get

# 2. Code generation (only if modifying Zorphy specs in packages/zuraffa_dashboard)
# (cd packages/zuraffa_dashboard && dart run build_runner build --delete-conflicting-outputs)

# 3. Format & strict analysis
cd packages/zuraffa_dashboard/example
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos

# 4. Run app-facing headless verification test
flutter test --concurrency=2 test/example_verification_test.dart

# 5. Run platform interface pure-Dart example offline
cd ../../zuraffa_dashboard_platform_interface/example && dart pub get && dart run

# 6. Run endorsed platform sibling Flutter tests offline
cd ../../zuraffa_dashboard_android/example && flutter pub get && flutter test --concurrency=2 test/example_verification_test.dart
cd ../../zuraffa_dashboard_ios/example && flutter pub get && flutter test --concurrency=2 test/example_verification_test.dart
cd ../../zuraffa_dashboard_macos/example && flutter pub get && flutter test --concurrency=2 test/example_verification_test.dart
```

- **Exit-code & output contract**: Prints `[PASS] REQ-XX: <title>` for each requirement, `[WORKAROUND arrrrny/zuraffa_dashboard#N]` or `[BLOCKED arrrrny/zuraffa_dashboard#N]` if an issue was filed, and ends with `ALL CHECKS PASSED` (exit 0). Any unexpected assertion failure exits non-zero.
- **Offline determinism strategy**: Use `InMemoryDashboardDataSource`, `InMemoryDashboardStore`, and `InMemoryDashboardAdapter` for pure-Dart domain/use-case/UI verification; use fake `DashboardChannelInvoke` callbacks for `MethodChannelZuraffaDashboard` and `MethodChannelDashboardAdapter`; use `TestDefaultBinaryMessengerBinding` mock handlers to verify `ZuraffaDashboardAndroid`, `ZuraffaDashboardIOS`, and `ZuraffaDashboardMacos` without any Android emulator, iOS simulator, or macOS `NSUserDefaults` side effects.

## 4. Exhaustive Requirements Matrix

| ID | Package / Barrel | Feature Area | Public Surface | Core Assertions | Status |
| -- | ---------------- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Core Entities & Zorphy Archetypes | `Dashboard`, `DashboardTile`, `TilePlacement` | Wire round-trip, `copyWith`, equality, corrupt-map rejection | PENDING |
| REQ-02 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Board Intents & Wire Codecs | `CreateDashboardIntent`, `ListDashboardsIntent`, `GetDashboardIntent`, `SaveDashboardIntent`, `ResetDashboardIntent` + `*WireCodecs` | Round-trip encode/decode via `*WireCodecs.table` | PENDING |
| REQ-03 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Tile Intents & Wire Codecs | `AddTileIntent`, `RemoveTileIntent`, `MoveTileIntent`, `ResizeTileIntent` + `*WireCodecs` | Round-trip encode/decode via `*WireCodecs.table` | PENDING |
| REQ-04 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Failures & Boundary Unwrap | `DashboardFailureCodes`, `DashboardFailures`, `DashboardResultUnwrap`, `ZorphyBoundaryUnwrap` | All failure factories match codes; unwrap helpers convert boundary errors | PENDING |
| REQ-05 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Port, Repository & Data Adapters | `DashboardPort`, `DashboardRepository`, `InMemoryDashboardDataSource`, `InMemoryDashboardStore`, `InMemoryDashboardAdapter`, `MethodChannelDashboardAdapter` | CRUD persistence parity across in-memory and fake-channel adapters | PENDING |
| REQ-06 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Board Lifecycle Use Cases | `CreateDashboardUseCase`, `ListDashboardsUseCase`, `GetDashboardUseCase`, `SaveDashboardUseCase`, `ResetDashboardUseCase` | Create/list/get/save/reset flows + missing-board error | PENDING |
| REQ-07 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Tile Manipulation Use Cases | `AddTileUseCase`, `RemoveTileUseCase`, `MoveTileUseCase`, `ResizeTileUseCase` | Add/move/resize/remove tile flows + invalid placement/missing tile errors | PENDING |
| REQ-08 | `zuraffa_dashboard` / `zuraffa_dashboard.dart` | Module, Registry & Service Facade | `DashboardModule`, `dashboardPorts`, `DashboardService` | Constructor injection, registry swap/reset, cancelled `ZfaContext` guard | PENDING |
| REQ-09 | `zuraffa_dashboard_platform_interface` / `zuraffa_dashboard_platform_interface.dart` | Platform Contract & Default Instance | `ZuraffaDashboardPlatform`, `DefaultZuraffaDashboardPlatform`, `zuraffaDashboardPlatforms`, `DashboardPlatformFailures`, `DashboardChannelError` | Default-safe behavior, registry override/reset, error mapping | PENDING |
| REQ-10 | `zuraffa_dashboard_platform_interface` / `zuraffa_dashboard_platform_interface.dart` | MethodChannel Client & Wire Format | `DashboardChannelInvoke`, `MethodChannelZuraffaDashboard`, `DashboardWire` | Encode/decode parity, channel error/malformed payload mapping | PENDING |
| REQ-11 | `zuraffa_dashboard_android`, `_ios`, `_macos` | Endorsed Platform Siblings Offline | `ZuraffaDashboardAndroid`, `ZuraffaDashboardIOS`, `ZuraffaDashboardMacos` | `registerWith()` swaps platform instance and completes fake channel round-trip | PENDING |
| REQ-12 | `zuraffa_dashboard` / `example/` | Pub.dev Hygiene & Full Flow Test | `packages/zuraffa_dashboard/example` | Non-boilerplate README, aligned `zuraffa_core`, `flutter test --concurrency=2` pass | PENDING |

### REQ-01: Core Entities & Zorphy Archetype Contracts

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `Dashboard`, `DashboardTile`, `TilePlacement` (plus generated Zorphy companions)
- **Scenario to Implement**: Construct nested `Dashboard` -> `DashboardTile` -> `TilePlacement` instances via `fromTrusted`, test `toWire()`/`fromWire()` round-trip, test `copyWith` updates including nullable fields, and pass malformed wire maps to `fromWire()`.
- **Assertions Required**:
  - `toWire()` / `fromWire()` preserves all tile configs, placement bounds, and `enabled`/`isDefault` flags.
  - Value equality and `hashCode` match on equivalent reconstructed objects.
  - Malformed maps return typed boundary errors instead of throwing.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check whether `DashboardTile.config` with nested lists/maps round-trips losslessly through `toWire()`/`fromWire()`.
  - Verify `copyWith` can clear optional fields without retaining old values.

### REQ-02: Board Lifecycle Intents & Wire Codec Tables

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `CreateDashboardIntent`, `ListDashboardsIntent`, `GetDashboardIntent`, `SaveDashboardIntent`, `ResetDashboardIntent`, `CreateDashboardIntentWireCodecs`, `ListDashboardsIntentWireCodecs`, `GetDashboardIntentWireCodecs`, `SaveDashboardIntentWireCodecs`, `ResetDashboardIntentWireCodecs` (plus generated Zorphy companions)
- **Scenario to Implement**: Instantiate each board lifecycle intent, encode via `toWire()`, decode via both `fromWire()` and its corresponding `*WireCodecs.table`, and verify corrupt payloads fail cleanly.
- **Assertions Required**:
  - Every board intent round-trips with equality intact.
  - Every `*WireCodecs` class exposes a functional codec table matching its intent type.
  - Corrupt wire maps fail deterministically with typed errors.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify none of the 5 `*WireCodecs` symbols are missing from the barrel export or broken on optional fields.
  - Check `ResetDashboardIntent` and `SaveDashboardIntent` preserve nested `Dashboard` payloads intact.

### REQ-03: Tile Manipulation Intents & Wire Codec Tables

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `AddTileIntent`, `RemoveTileIntent`, `MoveTileIntent`, `ResizeTileIntent`, `AddTileIntentWireCodecs`, `RemoveTileIntentWireCodecs`, `MoveTileIntentWireCodecs`, `ResizeTileIntentWireCodecs` (plus generated Zorphy companions)
- **Scenario to Implement**: Instantiate each tile intent, round-trip via `toWire()`/`fromWire()` and `*WireCodecs`, and probe invalid coordinate/span payloads.
- **Assertions Required**:
  - All 4 tile intents round-trip with equality intact.
  - All 4 `*WireCodecs` decode valid maps and reject corrupt maps cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Confirm `MoveTileIntent` and `ResizeTileIntent` reject non-integer row/column/span wire values cleanly.
  - Verify `AddTileIntent` preserves full `DashboardTile` nested wire encoding.

### REQ-04: Failure Vocabulary & Boundary Unwrap Helpers

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `DashboardFailureCodes`, `DashboardFailures`, `DashboardResultUnwrap`, `ZorphyBoundaryUnwrap`
- **Scenario to Implement**: Construct every `DashboardFailures` factory and compare its `.code` against `DashboardFailureCodes`; exercise `DashboardResultUnwrap` and `ZorphyBoundaryUnwrap` on both `Ok` / valid and `Err` / invalid boundary results.
- **Assertions Required**:
  - Every `DashboardFailures` factory emits a non-empty `AppFailure` matching the corresponding `DashboardFailureCodes` constant.
  - `DashboardResultUnwrap` and `ZorphyBoundaryUnwrap` unwrap valid values and convert failures without leaking raw exceptions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check for any mismatch between `DashboardFailureCodes` constants and the strings produced by `DashboardFailures`.
  - Verify extension methods are discoverable directly from `package:zuraffa_dashboard/zuraffa_dashboard.dart`.

### REQ-05: Port, Repository, DataSource, Store & Adapters

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `DashboardPort`, `DashboardRepository`, `InMemoryDashboardDataSource`, `InMemoryDashboardStore`, `InMemoryDashboardAdapter`, `MethodChannelDashboardAdapter`
- **Scenario to Implement**: Exercise `InMemoryDashboardStore` and `InMemoryDashboardDataSource` behind `DashboardRepository`, run the same save/get/list/delete sequence against `InMemoryDashboardAdapter` and `MethodChannelDashboardAdapter` (backed by a fake `DashboardChannelInvoke`), and trigger a channel error.
- **Assertions Required**:
  - Both `InMemoryDashboardAdapter` and `MethodChannelDashboardAdapter` satisfy identical `DashboardPort` CRUD semantics.
  - `DashboardRepository` delegates cleanly to `InMemoryDashboardDataSource` backed by `InMemoryDashboardStore`.
  - Errors from the fake channel surface as `Err(AppFailure)`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `MethodChannelDashboardAdapter` does not drop nested tile config keys during serialization.
  - Verify deleting or reading an absent dashboard ID yields a predictable `Ok(null)` or typed not-found failure.

### REQ-06: Board Lifecycle Use Cases

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `CreateDashboardUseCase`, `ListDashboardsUseCase`, `GetDashboardUseCase`, `SaveDashboardUseCase`, `ResetDashboardUseCase`
- **Scenario to Implement**: Wire all 5 use cases over `DashboardRepository` + `InMemoryDashboardDataSource`; create a default template board and a user board, list boards for the owner, get by id, save an edit, reset back to the default template, and query a missing board id.
- **Assertions Required**:
  - Create -> list -> get -> save -> reset produces the exact expected board state at each step.
  - Getting or resetting a missing board returns a typed `AppFailure`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `ResetDashboardUseCase` handles the case where no `isDefault` template exists for the owner.
  - Confirm cancelled `ZfaContext` stops execution and returns typed cancellation failure.

### REQ-07: Tile Manipulation Use Cases

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `AddTileUseCase`, `RemoveTileUseCase`, `MoveTileUseCase`, `ResizeTileUseCase`
- **Scenario to Implement**: Against a seeded dashboard, add a tile, move it, resize it, remove it, and test error paths (duplicate tile id, missing tile id, overlapping or out-of-bounds placement if enforced).
- **Assertions Required**:
  - Each tile use case persists its updated placement/tile list to the repository.
  - Invalid/missing tile operations yield typed `AppFailure` values.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `MoveTileUseCase` preserves `rowSpan`/`colSpan` and `ResizeTileUseCase` preserves `row`/`column`.
  - Check whether removing a non-existent tile returns `Err(AppFailure)` rather than silent no-op.

### REQ-08: `DashboardModule`, `dashboardPorts` & `DashboardService` Facade

- **Package & Barrel(s)**: `zuraffa_dashboard` — `package:zuraffa_dashboard/zuraffa_dashboard.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/lib/main.dart`, `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: `DashboardModule`, `dashboardPorts`, `DashboardService`
- **Scenario to Implement**: Register a custom port override on `dashboardPorts`, start `DashboardModule()` with default resolution, verify it uses the registered port, reset `dashboardPorts` and verify fallback to `InMemoryDashboardAdapter`, inject a custom port/repository/dataSource via constructor, and call `DashboardService` with a cancelled `ZfaContext`.
- **Assertions Required**:
  - `dashboardPorts` override and reset work deterministically without leaking across tests.
  - Constructor injection overrides take precedence over registry defaults.
  - Cancelled `ZfaContext` returns `Err(AppFailure)` via `ZfaPlatformCallGuard`, never throwing.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `DashboardModule.stop()` releases cleanly and permits a fresh `start()`.
  - Confirm `dashboardPorts` fallback matches documented pure-Dart in-memory behavior.

### REQ-09: `zuraffa_dashboard_platform_interface` Contract & Default Instance

- **Package & Barrel(s)**: `zuraffa_dashboard_platform_interface` — `package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard_platform_interface/example/bin/zuraffa_dashboard_platform_interface_example.dart`
- **Public Surface Covered**: `ZuraffaDashboardPlatform`, `DefaultZuraffaDashboardPlatform`, `zuraffaDashboardPlatforms`, `DashboardPlatformFailures`, `DashboardChannelError`
- **Scenario to Implement**: Exercise `DefaultZuraffaDashboardPlatform`, verify `ZuraffaDashboardPlatform.instance` token verification, swap and reset via `zuraffaDashboardPlatforms`, and construct `DashboardChannelError` + every `DashboardPlatformFailures` factory.
- **Assertions Required**:
  - Token verification accepts valid `ZuraffaDashboardPlatform` subclasses.
  - `zuraffaDashboardPlatforms` override and reset restore the default-safe instance.
  - `DashboardChannelError` converts through `DashboardPlatformFailures` into typed `AppFailure`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `DefaultZuraffaDashboardPlatform` never throws raw exceptions when invoked without a native plugin.

### REQ-10: `zuraffa_dashboard_platform_interface` MethodChannel Client & Wire Codec

- **Package & Barrel(s)**: `zuraffa_dashboard_platform_interface` — `package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart`
- **Target Example File(s)**: `packages/zuraffa_dashboard_platform_interface/example/bin/zuraffa_dashboard_platform_interface_example.dart`
- **Public Surface Covered**: `DashboardChannelInvoke`, `MethodChannelZuraffaDashboard`, `DashboardWire`
- **Scenario to Implement**: Inject a fake `DashboardChannelInvoke` into `MethodChannelZuraffaDashboard`, invoke every persistence method, round-trip wire payloads via `DashboardWire`, and simulate `DashboardChannelError` and malformed responses.
- **Assertions Required**:
  - `DashboardWire` preserves all dashboard JSON fields on encode/decode.
  - `MethodChannelZuraffaDashboard` sends canonical method names and handles errors as typed `AppFailure`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `MethodChannelZuraffaDashboard` rejects non-String / non-Map wire payloads cleanly without `TypeError`.

### REQ-11: Endorsed Platform Siblings Offline Verification

- **Package & Barrel(s)**: `zuraffa_dashboard_android`, `zuraffa_dashboard_ios`, `zuraffa_dashboard_macos` — `zuraffa_dashboard_android.dart`, `zuraffa_dashboard_ios.dart`, `zuraffa_dashboard_macos.dart`
- **Target Example File(s)**:
  - `packages/zuraffa_dashboard_android/example/lib/main.dart`, `packages/zuraffa_dashboard_android/example/test/example_verification_test.dart`
  - `packages/zuraffa_dashboard_ios/example/lib/main.dart`, `packages/zuraffa_dashboard_ios/example/test/example_verification_test.dart`
  - `packages/zuraffa_dashboard_macos/example/lib/main.dart`, `packages/zuraffa_dashboard_macos/example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZuraffaDashboardAndroid`, `ZuraffaDashboardIOS`, `ZuraffaDashboardMacos`
- **Scenario to Implement**: Under `TestWidgetsFlutterBinding.ensureInitialized()`, mock the plugin `MethodChannel` with `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler`, call `registerWith()` on each sibling class, verify `ZuraffaDashboardPlatform.instance` becomes the registered instance, run save/load/list/delete + error round-trips, and clean up the mock handler.
- **Assertions Required**:
  - Each `registerWith()` sets `ZuraffaDashboardPlatform.instance` to its respective concrete type.
  - Every mocked method call succeeds with expected channel arguments and translates `PlatformException` to typed `AppFailure`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check for method-channel name drift between `zuraffa_dashboard_android`, `_ios`, `_macos`, and `zuraffa_dashboard_platform_interface`.
  - Confirm `ZuraffaDashboardMacos` casing matches the barrel export (note `Macos`, not `MacOS`).

### REQ-12: Example App Pub.dev Hygiene & End-to-End Verification

- **Package & Barrel(s)**: `zuraffa_dashboard` — `packages/zuraffa_dashboard/example` (plus `pubspec.yaml` and `README.md` across all 5 packages)
- **Target Example File(s)**: `packages/zuraffa_dashboard/example/README.md`, `packages/zuraffa_dashboard/example/pubspec.yaml`, `packages/zuraffa_dashboard/example/test/example_verification_test.dart`
- **Public Surface Covered**: Complete `zuraffa_dashboard` example host app (`dashboard_grid.dart`, `main.dart`, `dashboard_flow_test.dart`) and pub.dev metadata across all 5 packages
- **Scenario to Implement**: Replace the unmodified Flutter boilerplate `README.md` with a feature x surface x assertion table and run commands; flag and align stale `zuraffa_core: ^8.0.0-dev.51` in `example/pubspec.yaml`; ensure every sibling `example/` carries a valid `pubspec.yaml` (`publish_to: none`) and `README.md`; run `flutter test --concurrency=2`.
- **Assertions Required**:
  - No boilerplate `# example / A new Flutter project.` README remains.
  - `zuraffa_core` constraint drift (`^8.0.0-dev.51` vs `8.0.0-dev.66`) is reported and resolved or tracked.
  - Example runner prints `[PASS] REQ-01` through `[PASS] REQ-12` and ends with `ALL CHECKS PASSED`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify whether `packages/zuraffa_dashboard/example/pubspec.yaml` resolves cleanly both inside the workspace and in pub.dev dry-run checks (note `name: example` and no `path:` dependencies).

## 5. Public API Coverage Accounting

| Package | Barrel | Total Symbols | Primary Symbols | Zorphy Companions (Parents) | Covered by REQs | Unaccounted |
| ------- | ------ | ------------- | --------------- | --------------------------- | --------------- | ----------- |
| `zuraffa_dashboard` | `zuraffa_dashboard.dart` | 93 | 43 | 50 (12: `Dashboard`, `DashboardTile`, `TilePlacement`, `CreateDashboardIntent`, `ListDashboardsIntent`, `GetDashboardIntent`, `SaveDashboardIntent`, `AddTileIntent`, `RemoveTileIntent`, `MoveTileIntent`, `ResizeTileIntent`, `ResetDashboardIntent`) | `REQ-01..REQ-08`, `REQ-12` | `0` |
| `zuraffa_dashboard_platform_interface` | `zuraffa_dashboard_platform_interface.dart` | 8 | 8 | 0 (0) | `REQ-09..REQ-10` | `0` |
| `zuraffa_dashboard_android` | `zuraffa_dashboard_android.dart` | 1 | 1 | 0 (0) | `REQ-11` | `0` |
| `zuraffa_dashboard_ios` | `zuraffa_dashboard_ios.dart` | 1 | 1 | 0 (0) | `REQ-11` | `0` |
| `zuraffa_dashboard_macos` | `zuraffa_dashboard_macos.dart` | 1 | 1 | 0 (0) | `REQ-11` | `0` |

## 6. Gap & Workaround Log

Appended in real time by `package-example-build` whenever a real package or ecosystem misfire is discovered and filed via `/oracle-create-issue`.

| Req ID | Owning Repo | Misfire Summary | Issue (`/oracle-create-issue`) | Workaround / Status |
| ------ | ----------- | --------------- | ------------------------------ | ------------------- |
