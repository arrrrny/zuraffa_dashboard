import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

/// The Macos entrypoint: registers the MethodChannel implementation in the
/// shared platform registry, so `MethodChannelDashboardAdapter` routes to the
/// Swift plugin and any app depending on this package gets on-device layout
/// persistence by default.
class ZuraffaDashboardMacos {
  static void registerWith() {
    ZuraffaDashboardPlatform.instance = MethodChannelZuraffaDashboard();
  }
}
