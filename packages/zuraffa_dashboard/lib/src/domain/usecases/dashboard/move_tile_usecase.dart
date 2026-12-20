import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../errors/dashboard_errors.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Tile management (FR-003): moves the tile to the guarded placement
/// (row/column validated, spans unchanged); an unknown tile raises the
/// typed `tile_not_found` failure. Persists through the repository.
final class MoveTileUseCase extends ZfaUseCase<MoveTileIntent, Dashboard> {
  MoveTileUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Dashboard> execute(MoveTileIntent intent, ZfaContext ctx) async {
    final dashboard = (await _repository.get(intent.dashboardId, ctx)).orThrow;
    ctx.throwIfCancelled();
    final target = dashboard.tiles.where((t) => t.id == intent.tileId).toList();
    if (target.isEmpty) {
      throw DashboardFailures.tileNotFound(intent.dashboardId, intent.tileId);
    }
    if (intent.row < 0) {
      throw ArgumentError.value(intent.row, 'row', 'must be >= 0');
    }
    if (intent.column < 0) {
      throw ArgumentError.value(intent.column, 'column', 'must be >= 0');
    }
    final placement = target.first.placement.copyWith(
      row: intent.row,
      column: intent.column,
    );
    final updated = dashboard.copyWith(
      tiles: [
        for (final t in dashboard.tiles)
          if (t.id == intent.tileId) t.copyWith(placement: placement) else t,
      ],
    );
    return (await _repository.update(updated, ctx)).orThrow;
  }
}
