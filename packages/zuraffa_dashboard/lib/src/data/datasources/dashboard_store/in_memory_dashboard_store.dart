import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../../domain/entities/dashboard/dashboard.dart';
import '../../../domain/entities/dashboard_tile/dashboard_tile.dart';
import '../../../domain/errors/dashboard_errors.dart';
import '../dashboard/dashboard_datasource.dart';

/// Pure-Dart in-memory dashboard store (FR-002): the shared state behind
/// the in-memory datasource adapter, so the whole dashboard layer — and
/// every host app's dashboard logic — runs and tests without a platform.
///
/// Used as the default store wired by `DashboardModule`; swap in backed
/// implementations of the same datasource contract for production
/// persistence.
class InMemoryDashboardStore {
  /// The stored boards, keyed by dashboard id.
  final Map<String, Dashboard> dashboards = {};

  /// Removes every stored dashboard (useful between tests).
  void clear() {
    dashboards.clear();
  }
}

/// The in-memory [DashboardDataSource]: reads and writes through the
/// shared [InMemoryDashboardStore].
///
/// Every method answers a [Result] and never throws: the
/// [ZfaPlatformCallGuard] turns a cancelled/expired context into its typed
/// abort failure (`Err(AppFailure)`) instead of an uncaught
/// `ZfaContextAbortedException` (zuraffa_core#362).
class InMemoryDashboardDataSource implements DashboardDataSource {
  InMemoryDashboardDataSource(this.store);

  /// The shared backing state.
  final InMemoryDashboardStore store;

  @override
  Future<Result<Dashboard, AppFailure>> newDashboard({
    required String id,
    required String title,
    required String owner,
    required ZfaContext context,
  }) => const ZfaPlatformCallGuard().run(
    () async => Dashboard.fromTrusted(
      id: id,
      title: title,
      owner: owner,
      tiles: const [],
      isDefault: false,
    ),
    context: context,
  );

  @override
  Future<Result<DashboardTile, AppFailure>> decodeTile(
    Map<String, Object?> wire,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(
    () async => _decodeWire(DashboardTile.fromWire(wire)),
    context: context,
  );

  @override
  Future<Result<Dashboard, AppFailure>> decodeDashboard(
    Map<String, Object?> wire,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(
    () async => _decodeWire(Dashboard.fromWire(wire)),
    context: context,
  );

  /// A boundary violation becomes the kernel's typed failure, never a raw
  /// [StateError] escaping the data layer.
  static T _decodeWire<T>(ZorphyBoundaryResult<T> decoded) => decoded.fold(
    (value) => value,
    (error) => throw AppFailure.boundaryViolation(
      message: 'Malformed ${error.targetType} wire payload',
      violations: error.violations,
      code: 'wire.invalid',
    ),
  );

  @override
  Future<Result<Dashboard, AppFailure>> get(String id, ZfaContext context) =>
      const ZfaPlatformCallGuard().run(() async {
        final dashboard = store.dashboards[id];
        if (dashboard == null) {
          throw DashboardFailures.dashboardNotFound(id);
        }
        return dashboard;
      }, context: context);

  @override
  Future<Result<List<Dashboard>, AppFailure>> getList(
    String? owner,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(() async {
    final all = store.dashboards.values.toList(growable: false);
    if (owner == null || owner.isEmpty) return all;
    return all.where((d) => d.owner == owner).toList(growable: false);
  }, context: context);

  @override
  Future<Result<Dashboard, AppFailure>> update(
    Dashboard dashboard,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(() async {
    store.dashboards[dashboard.id] = dashboard;
    return dashboard;
  }, context: context);

  @override
  Future<Result<Dashboard, AppFailure>> create(
    Dashboard dashboard,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(() async {
    if (store.dashboards.containsKey(dashboard.id)) {
      throw DashboardFailures.duplicateDashboard(dashboard.id);
    }
    store.dashboards[dashboard.id] = dashboard;
    return dashboard;
  }, context: context);
}
