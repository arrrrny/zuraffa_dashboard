import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../entities/tile_placement/tile_placement.dart';
import '../../errors/dashboard_errors.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Tile management (FR-003): resizes the tile through the guarded
/// [createTilePlacement] (spans >= 1, position unchanged); an unknown tile
/// raises the typed `tile_not_found` failure. Persists through the
/// repository.
final class ResizeTileUseCase extends ZfaUseCase<ResizeTileIntent, Dashboard> {
  ResizeTileUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Dashboard> execute(ResizeTileIntent intent, ZfaContext ctx) async {
    final dashboard = (await _repository.get(intent.dashboardId, ctx)).orThrow;
    ctx.throwIfCancelled();
    final target = dashboard.tiles.where((t) => t.id == intent.tileId).toList();
    if (target.isEmpty) {
      throw DashboardFailures.tileNotFound(intent.dashboardId, intent.tileId);
    }
    final placement = createTilePlacement(
      row: target.first.placement.row,
      column: target.first.placement.column,
      rowSpan: intent.rowSpan,
      colSpan: intent.colSpan,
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
