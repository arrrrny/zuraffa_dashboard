# zuraffa_dashboard_platform_interface Example

Pure-Dart offline runner verifying `ZuraffaDashboardPlatform`, `DefaultZuraffaDashboardPlatform`, `zuraffaDashboardPlatforms`, `DashboardPlatformFailures`, `DashboardChannelError`, `DashboardChannelInvoke`, `MethodChannelZuraffaDashboard`, and `DashboardWire` using a fake channel invoke callback.

## Setup & Run

```bash
cd packages/zuraffa_dashboard_platform_interface/example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run
```

## Feature × Public Surface × Assertion Matrix

| Req ID | Feature Area | Public Surface | Assertions |
| ------ | ------------ | -------------- | ---------- |
| REQ-09 | Platform Contract & Default Instance | `ZuraffaDashboardPlatform`, `DefaultZuraffaDashboardPlatform`, `zuraffaDashboardPlatforms`, `DashboardPlatformFailures`, `DashboardChannelError` | Default no-ops, cancelled context failure, token verification, registry swap/reset, native error mapping |
| REQ-10 | MethodChannel Client & Wire Format | `DashboardChannelInvoke`, `MethodChannelZuraffaDashboard`, `DashboardWire` | Encode/decode parity, canonical method names, `DashboardChannelError` & malformed payload mapping |

## Known Gaps & Workarounds

None.
