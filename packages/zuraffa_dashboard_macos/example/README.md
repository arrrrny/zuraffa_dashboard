# zuraffa_dashboard_macos Example

Offline Flutter example verifying `ZuraffaDashboardMacos.registerWith()` and `MethodChannel` round-trips via `TestDefaultBinaryMessengerBinding`.

## Setup & Run

```bash
cd packages/zuraffa_dashboard_macos/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart
```

## Coverage

| Req ID | Public Surface | Assertions |
| ------ | -------------- | ---------- |
| REQ-11 | `ZuraffaDashboardMacos` | `registerWith()`, save/load/remove/removeAll over fake `BinaryMessenger`, `PlatformException` & `MissingPluginException` mapping |

## Known Gaps & Workarounds

None.
