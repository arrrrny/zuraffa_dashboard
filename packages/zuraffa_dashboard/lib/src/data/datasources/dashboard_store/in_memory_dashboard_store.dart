import 'package:zuraffa_core/zuraffa_core.dart';

import '../../../domain/entities/dashboard/dashboard.dart';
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

/// Shared helpers for the in-memory datasource adapters (sibling idiom).
class InMemoryStoreOps {
  /// The typed not-found failure for [what].
  static AppFailure notFound(String what) => AppFailure.notFound(
    message: 'No $what matches the query.',
    code: 'not_found',
  );

  /// Reads a required non-empty [key] from a query-shaped [params] map.
  static String require(Map<String, dynamic>? params, String key) {
    final value = params?[key];
    if (value is String && value.isNotEmpty) return value;
    throw AppFailure.unexpected(
      message: 'Query is missing the required "$key" parameter.',
      code: 'invalid_query',
    );
  }
}

/// The in-memory [DashboardDataSource]: reads and writes through the
/// shared [InMemoryDashboardStore].
class InMemoryDashboardDataSource implements DashboardDataSource {
  InMemoryDashboardDataSource(this.store);

  /// The shared backing state.
  final InMemoryDashboardStore store;

  @override
  Future<Result<Dashboard, AppFailure>> get(
    String id,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    final dashboard = store.dashboards[id];
    if (dashboard == null) {
      return Err(DashboardFailures.dashboardNotFound(id));
    }
    return Ok(dashboard);
  }

  @override
  Future<Result<List<Dashboard>, AppFailure>> getList(
    String? owner,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    final all = store.dashboards.values.toList(growable: false);
    if (owner == null || owner.isEmpty) return Ok(all);
    return Ok(all.where((d) => d.owner == owner).toList(growable: false));
  }

  @override
  Future<Result<Dashboard, AppFailure>> update(
    Dashboard dashboard,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    store.dashboards[dashboard.id] = dashboard;
    return Ok(dashboard);
  }

  @override
  Future<Result<Dashboard, AppFailure>> create(
    Dashboard dashboard,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    if (store.dashboards.containsKey(dashboard.id)) {
      return Err(DashboardFailures.duplicateDashboard(dashboard.id));
    }
    store.dashboards[dashboard.id] = dashboard;
    return Ok(dashboard);
  }
}
