import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Dashboard query (FR-003): lists the dashboards owned by
/// [ListDashboardsIntent.owner]. An unknown owner yields an empty list.
final class ListDashboardsUseCase
    extends ZfaUseCase<ListDashboardsIntent, List<Dashboard>> {
  ListDashboardsUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<List<Dashboard>> execute(
    ListDashboardsIntent intent,
    ZfaContext ctx,
  ) async {
    return (await _repository.getList(intent.owner, ctx)).orThrow;
  }
}
