import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../entities/dashboard_tile/dashboard_tile.dart';
import '../../errors/dashboard_errors.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Tile management (FR-003): appends [AddTileIntent.tile] to the board,
/// rejecting duplicate tile ids. The mutated board persists through the
/// repository.
final class AddTileUseCase extends ZfaUseCase<AddTileIntent, Dashboard> {
  AddTileUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Dashboard> execute(AddTileIntent intent, ZfaContext ctx) async {
    final tile = DashboardTile.fromJson(Map<String, dynamic>.from(intent.tile))
        .orThrow;
    final dashboard = (await _repository.get(intent.dashboardId, ctx)).orThrow;
    ctx.throwIfCancelled();
    final exists = dashboard.tiles.any((t) => t.id == tile.id);
    if (exists) {
      throw DashboardFailures.duplicateTile(intent.dashboardId, tile.id);
    }
    final updated = dashboard.copyWith(tiles: [...dashboard.tiles, tile]);
    return (await _repository.update(updated, ctx)).orThrow;
  }
}
