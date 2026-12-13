import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Dashboard query (FR-003): returns the stored board for
/// [GetDashboardIntent.id]; an unknown id raises the typed
/// `dashboard_not_found` failure.
final class GetDashboardUseCase
    extends ZfaUseCase<GetDashboardIntent, Dashboard> {
  GetDashboardUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Dashboard> execute(GetDashboardIntent intent, ZfaContext ctx) async {
    return (await _repository.get(intent.id, ctx)).orThrow;
  }
}
