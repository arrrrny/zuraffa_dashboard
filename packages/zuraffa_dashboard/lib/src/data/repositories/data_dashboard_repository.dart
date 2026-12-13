import 'package:zuraffa_core/zuraffa_core.dart';

import '../../domain/entities/dashboard/dashboard.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard/dashboard_datasource.dart';

/// Data-layer [DashboardRepository] (FR-002): delegates to the
/// [DashboardDataSource]; swap datasources without touching the domain.
class DataDashboardRepository implements DashboardRepository {
  DataDashboardRepository(this._dataSource);

  final DashboardDataSource _dataSource;

  @override
  Future<Result<Dashboard, AppFailure>> get(String id, ZfaContext context) =>
      _dataSource.get(id, context);

  @override
  Future<Result<List<Dashboard>, AppFailure>> getList(
    String? owner,
    ZfaContext context,
  ) => _dataSource.getList(owner, context);

  @override
  Future<Result<Dashboard, AppFailure>> create(
    Dashboard dashboard,
    ZfaContext context,
  ) => _dataSource.create(dashboard, context);

  @override
  Future<Result<Dashboard, AppFailure>> update(
    Dashboard dashboard,
    ZfaContext context,
  ) => _dataSource.update(dashboard, context);
}
