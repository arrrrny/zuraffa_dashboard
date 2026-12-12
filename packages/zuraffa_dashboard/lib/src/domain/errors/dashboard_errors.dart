import 'package:zuraffa_core/zuraffa_core.dart';

/// Stable machine-readable codes the dashboard layer reports.
abstract final class DashboardFailureCodes {
  /// No dashboard matches the queried id.
  static const String dashboardNotFound = 'dashboard_not_found';

  /// No tile matches the queried id within its dashboard.
  static const String tileNotFound = 'tile_not_found';

  /// The dashboard already holds a tile with the incoming id.
  static const String duplicateTile = 'duplicate_tile';

  /// A dashboard with the incoming id already exists.
  static const String duplicateDashboard = 'duplicate_dashboard';
}

/// Typed dashboard failures (FR-003 contracts), built as [AppFailure]
/// variants with stable wire codes so hosts can match on `code`.
abstract final class DashboardFailures {
  /// No dashboard matches the queried [id].
  static AppFailure dashboardNotFound(String id) => AppFailure.notFound(
    message: 'No dashboard with id "$id" exists.',
    code: DashboardFailureCodes.dashboardNotFound,
  );

  /// No tile matches the queried [tileId] within [dashboardId].
  static AppFailure tileNotFound(String dashboardId, String tileId) =>
      AppFailure.notFound(
        message: 'Dashboard "$dashboardId" has no tile with id "$tileId".',
        code: DashboardFailureCodes.tileNotFound,
      );

  /// The dashboard already holds a tile with the incoming [tileId].
  static AppFailure duplicateTile(String dashboardId, String tileId) =>
      AppFailure.conflict(
        message: 'Dashboard "$dashboardId" already has a tile "$tileId".',
        code: DashboardFailureCodes.duplicateTile,
      );

  /// A dashboard with the incoming [id] already exists.
  static AppFailure duplicateDashboard(String id) => AppFailure.conflict(
    message: 'A dashboard with id "$id" already exists.',
    code: DashboardFailureCodes.duplicateDashboard,
  );
}
