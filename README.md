<!-- ZURAFFA-LAUNCH-PROMO (valid until Dec 1, 2026) -->
## 🦒 [Zuraffa Browser](https://zuraffa.com) — now live

<div align="center">
  <a href="https://zuraffa.com"><img src="https://zuraffa.com/img/zuraffa-browser-home.jpg" alt="Zuraffa Browser — 10 Browsers. One window." width="800"></a>
</div>

**[Zuraffa Browser](https://zuraffa.com)** — the multi-tasking browser for AI agents & humans — is live on the [Mac App Store](https://apps.apple.com/app/id6811352058).

🎁 **Launch offer: 6 months free with code `ZURAFFA`** — no credit card, no subscription, no payment. Redeem in-app until **Dec 1, 2026**.

---

# zuraffa_dashboard

Typed, persistence-backed dashboard layouts for the Zuraffa ecosystem —
clean architecture end to end: Zuraffa entities → datasources/repositories →
use cases → a `DashboardService` facade composed by `DashboardModule` (a
`ZfaModule` with constructor injection, no service locator), with federated
android/ios/macos implementations that persist layouts to platform
preferences.

Built on the Zuraffa v8 kernel ([`zuraffa_core`](https://pub.dev/packages/zuraffa_core)).

## Packages

| Package | Pub | Description |
| --- | --- | --- |
| [`zuraffa_dashboard`](packages/zuraffa_dashboard) | — | App-facing package: entities, repository, use cases, service, DI; endorses the platform implementations |
| [`zuraffa_dashboard_platform_interface`](packages/zuraffa_dashboard_platform_interface) | — | Native contract (MethodChannel protocol) + default-safe platform instance |
| [`zuraffa_dashboard_android`](packages/zuraffa_dashboard_android) | — | Android implementation (SharedPreferences) |
| [`zuraffa_dashboard_ios`](packages/zuraffa_dashboard_ios) | — | iOS implementation (NSUserDefaults) |
| [`zuraffa_dashboard_macos`](packages/zuraffa_dashboard_macos) | — | macOS implementation (NSUserDefaults) |

## Usage

```dart
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';

final module = DashboardModule();
final context = ZfaContext.root();
(await module.start(context)).orThrow;

final dashboards = module.service;
final board = (await dashboards.create(
  id: 'main', title: 'Main', owner: currentUser.id, context: context,
)).orThrow;
(await dashboards.addTile(
  board.id,
  DashboardTile.fromTrusted(
    id: 'tile.sales',
    type: 'chart.sales',
    title: 'Sales',
    placement: TilePlacement.fromTrusted(
      row: 0, column: 0, rowSpan: 1, colSpan: 2,
    ),
    enabled: true,
    config: const {'metric': 'revenue'},
  ),
  context,
)).orThrow;
```

`DashboardModule` composes the object graph with constructor injection (no
service locator): pass `port`, `repository` or `dataSource` to override any
collaborator. The default port comes from `dashboardPorts`, a resettable
`ZuraffaDashboardPlatform`-aware `ZfaPlatformPortRegistry`: the federated
platform packages register their native implementation at app start, and until
one does the module answers the pure-Dart in-memory adapter. Every
`Result`-returning call is guarded (`ZfaPlatformCallGuard`), so a cancelled or
expired `ZfaContext` arrives as `Err(AppFailure)`, never a thrown exception.

## Repo layout

```
packages/   the five federated packages (+ example app)
scripts/    publish pipeline (prepare → publish → push-to-master)
specs/      spec-kit feature specs driving the code (TDD)
PUBLISH.md  the release workflow
```

## Development

The repository is one pub workspace (`resolution: workspace` in every
package), so a single resolve at the root covers all five packages:

```bash
flutter pub get
dart analyze
flutter test --concurrency=2 packages/zuraffa_dashboard/test \
  packages/zuraffa_dashboard_platform_interface/test
```

See [PUBLISH.md](PUBLISH.md) for the full publish workflow.
