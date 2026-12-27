# zuraffa_dashboard Example

Runnable Flutter example and headless verification suite exercising the full `zuraffa_dashboard` federated plugin family offline.

## Workspace & Local Resolution

This example is a member of the root Dart pub workspace (`resolution: workspace`), so `zuraffa_dashboard`, `zuraffa_dashboard_platform_interface`, `zuraffa_dashboard_android`, `zuraffa_dashboard_ios`, and `zuraffa_dashboard_macos` resolve directly to their local workspace copies without committed `dependency_overrides`.

Each endorsed sibling package also carries its own standalone pub.dev-discoverable `example/` using local relative `path:` dependencies.

## Setup & Run Commands

```bash
# Resolve workspace dependencies from repo root
flutter pub get

# Format & analyze
cd packages/zuraffa_dashboard/example
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos

# Run headless verification suite (REQ-01..REQ-12)
flutter test --concurrency=2 test/example_verification_test.dart

# Run interactive example host flow test
flutter test --concurrency=2 test/dashboard_flow_test.dart

# Run the interactive app on a device/emulator
flutter run
```

## Sibling Examples

```bash
# Pure-Dart platform interface runner (REQ-09, REQ-10)
cd packages/zuraffa_dashboard_platform_interface/example
dart pub get && dart run

# Offline endorsed platform sibling verification (REQ-11)
cd packages/zuraffa_dashboard_android/example
flutter pub get && flutter test --concurrency=2 test/example_verification_test.dart

cd packages/zuraffa_dashboard_ios/example
flutter pub get && flutter test --concurrency=2 test/example_verification_test.dart

cd packages/zuraffa_dashboard_macos/example
flutter pub get && flutter test --concurrency=2 test/example_verification_test.dart
```

## Feature × Public Surface × Assertion Matrix

| Req ID | Feature Area | Public Surface | Assertions |
| ------ | ------------ | -------------- | ---------- |
| REQ-01 | Core Entities & Zorphy Archetypes | `Dashboard`, `DashboardTile`, `TilePlacement` | `toWire()`/`fromWire()`, `toJson()`/`fromJson()`, `copyWith`, equality, nested config, corrupt map rejection |
| REQ-02 | Board Intents & Wire Codecs | `CreateDashboardIntent`, `ListDashboardsIntent`, `GetDashboardIntent`, `SaveDashboardIntent`, `ResetDashboardIntent` + `*WireCodecs` | Round-trip via `toWire()`/`fromWire()` & `*WireCodecs.table`, corrupt map rejection |
| REQ-03 | Tile Intents & Wire Codecs | `AddTileIntent`, `RemoveTileIntent`, `MoveTileIntent`, `ResizeTileIntent` + `*WireCodecs` | Round-trip via `*WireCodecs.table`, non-int coordinate/span rejection |
| REQ-04 | Failures & Boundary Unwrap | `DashboardFailureCodes`, `DashboardFailures`, `DashboardResultUnwrap`, `ZorphyBoundaryUnwrap` | Code parity, `orThrow` unwrap for `Ok`/`Err` and `BoundaryOk`/`BoundaryErr` |
| REQ-05 | Port, Repository & Data Adapters | `DashboardPort`, `DashboardRepository`, `InMemoryDashboardDataSource`, `InMemoryDashboardStore`, `InMemoryDashboardAdapter`, `MethodChannelDashboardAdapter` | CRUD parity across in-memory and fake-channel adapters, nested config fidelity, channel error mapping |
| REQ-06 | Board Lifecycle Use Cases | `CreateDashboardUseCase`, `ListDashboardsUseCase`, `GetDashboardUseCase`, `SaveDashboardUseCase`, `ResetDashboardUseCase` | Create/list/get/save/reset flow, missing board errors, owner without default template |
| REQ-07 | Tile Manipulation Use Cases | `AddTileUseCase`, `RemoveTileUseCase`, `MoveTileUseCase`, `ResizeTileUseCase` | Add/duplicate/move/resize/remove persistence, missing tile errors |
| REQ-08 | Module, Registry & Service Facade | `DashboardModule`, `dashboardPorts`, `DashboardService` | Default fallback, registry override/reset, constructor injection, cancelled `ZfaContext` guard |
| REQ-09 | Platform Contract & Default Instance | `ZuraffaDashboardPlatform`, `DefaultZuraffaDashboardPlatform`, `zuraffaDashboardPlatforms`, `DashboardPlatformFailures`, `DashboardChannelError` | Default no-ops, token check, registry override/reset, error mapping |
| REQ-10 | MethodChannel Client & Wire Format | `DashboardChannelInvoke`, `MethodChannelZuraffaDashboard`, `DashboardWire` | Encode/decode parity, channel error mapping, malformed payload guard |
| REQ-11 | Endorsed Platform Siblings Offline | `ZuraffaDashboardAndroid`, `ZuraffaDashboardIOS`, `ZuraffaDashboardMacos` | `registerWith()`, fake `BinaryMessenger` CRUD round-trip, `PlatformException` mapping |
| REQ-12 | Pub.dev Hygiene & Full Flow Test | `packages/zuraffa_dashboard/example` + sibling `example/` packages | Non-boilerplate README, aligned `zuraffa_core: ^8.0.0-dev.58`, `publish_to: none` everywhere |

## Known Gaps & Workarounds

None — all 12 requirements passed cleanly with no package defects discovered during verification.
