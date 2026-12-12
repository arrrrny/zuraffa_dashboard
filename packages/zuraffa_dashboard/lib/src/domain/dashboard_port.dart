import 'package:zuraffa_core/zuraffa_core.dart';

import 'entities/dashboard_tile/dashboard_tile.dart';

/// The technology-agnostic dashboard contract (FR-005).
///
/// Consumers program against this port; platform adapters
/// (zuraffa_dashboard_android/ios/…) implement it. The default
/// [InMemoryDashboardAdapter] is a pure-Dart state machine so the whole
/// package — and every app's dashboard logic — tests without a platform.
///
/// Every method takes the caller's [ZfaContext] last and answers a
/// [Result]: a platform or transport error is a typed [AppFailure], never a
/// raw exception.
abstract interface class DashboardPort {
  /// Loads every persisted layout keyed by dashboard id. Absent ids are
  /// simply missing from the map; an empty map means nothing persisted.
  Future<Result<Map<String, List<DashboardTile>>, AppFailure>> loadLayouts(
    ZfaContext context,
  );

  /// Persists [tiles] as the layout of [dashboardId], overwriting any
  /// previous layout for that id atomically.
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<DashboardTile> tiles,
    ZfaContext context,
  );

  /// Removes the layout of [dashboardId]; a no-op when absent.
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  );

  /// Removes every persisted layout.
  Future<Result<void, AppFailure>> removeAll(ZfaContext context);
}
