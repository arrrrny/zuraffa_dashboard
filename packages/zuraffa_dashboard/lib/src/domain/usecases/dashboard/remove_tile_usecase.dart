import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../errors/dashboard_errors.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Tile management (FR-003): removes the tile identified by
/// [RemoveTileIntent.tileId] from the board; an unknown tile raises the
/// typed `tile_not_found` failure. The mutated board persists.
final class RemoveTileUseCase extends ZfaUseCase<RemoveTileIntent, Dashboard> {
  RemoveTileUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Dashboard> execute(RemoveTileIntent intent, ZfaContext ctx) async {
    final dashboard = (await _repository.get(intent.dashboardId, ctx)).orThrow;
    ctx.throwIfCancelled();
    if (!dashboard.tiles.any((t) => t.id == intent.tileId)) {
      throw DashboardFailures.tileNotFound(intent.dashboardId, intent.tileId);
    }
    final updated = dashboard.copyWith(
      tiles: dashboard.tiles.where((t) => t.id != intent.tileId).toList(),
    );
    return (await _repository.update(updated, ctx)).orThrow;
  }
}
