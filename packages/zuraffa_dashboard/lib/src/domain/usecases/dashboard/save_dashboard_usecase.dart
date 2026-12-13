import 'package:zuraffa_core/zuraffa_core.dart';

import '../../dashboard_port.dart';
import '../../entities/dashboard/dashboard.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Dashboard lifecycle (FR-003): persists the given board through BOTH
/// persistence faces — the repository (domain state) and the port (the
/// layout snapshot platform adapters mirror).
final class SaveDashboardUseCase extends ZfaUseCase<SaveDashboardIntent, void> {
  SaveDashboardUseCase(this._repository, this._port);

  final DashboardRepository _repository;
  final DashboardPort _port;

  @override
  Future<void> execute(SaveDashboardIntent intent, ZfaContext ctx) async {
    final dashboard = Dashboard.fromJson(
      Map<String, dynamic>.from(intent.dashboard),
    ).orThrow;
    ctx.throwIfCancelled();
    final updated = (await _repository.update(dashboard, ctx)).orThrow;
    (await _port.saveLayout(updated.id, updated.tiles, ctx)).orThrow;
  }
}
