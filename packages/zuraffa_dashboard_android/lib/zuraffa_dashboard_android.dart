import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

/// The Android entrypoint: registers the MethodChannel implementation in the
/// shared platform registry, so `MethodChannelDashboardAdapter` routes to the
/// Kotlin plugin and any app depending on this package gets on-device layout
/// persistence by default.
class ZuraffaDashboardAndroid {
  static void registerWith() {
    ZuraffaDashboardPlatform.instance = MethodChannelZuraffaDashboard();
  }
}
