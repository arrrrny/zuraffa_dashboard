import 'package:zuraffa_core/zuraffa_core.dart';

import '../../dashboard_port.dart';
import '../../entities/dashboard/dashboard.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Dashboard lifecycle (FR-003): restores the board's tiles from the
/// owner's default template (the board flagged `isDefault`). Without a
/// template the board resets to empty. The port layout mirrors the reset.
final class ResetDashboardUseCase
    extends ZfaUseCase<ResetDashboardIntent, Dashboard> {
  ResetDashboardUseCase(this._repository, this._port);

  final DashboardRepository _repository;
  final DashboardPort _port;

  @override
  Future<Dashboard> execute(ResetDashboardIntent intent, ZfaContext ctx) async {
    final dashboard = (await _repository.get(intent.dashboardId, ctx)).orThrow;
    ctx.throwIfCancelled();
    final ownerBoards = (await _repository.getList(
      dashboard.owner,
      ctx,
    )).orThrow;
    ctx.throwIfCancelled();
    final templates = ownerBoards.where((b) => b.isDefault).toList();
    final restored = dashboard.copyWith(
      tiles: templates.isEmpty ? const [] : List.of(templates.first.tiles),
    );
    final updated = (await _repository.update(restored, ctx)).orThrow;
    (await _port.saveLayout(updated.id, updated.tiles, ctx)).orThrow;
    return updated;
  }
}
