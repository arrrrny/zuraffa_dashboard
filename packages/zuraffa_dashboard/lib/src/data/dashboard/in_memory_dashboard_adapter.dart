import 'package:zuraffa_core/zuraffa_core.dart';

import '../../domain/dashboard_port.dart';
import '../../domain/entities/dashboard_tile/dashboard_tile.dart';

/// The pure-Dart default [DashboardPort] (FR-005): an in-memory state
/// machine so the package runs and tests without any platform. Federated
/// platform packages replace it via `setPlatformDashboardPortFactory`.
class InMemoryDashboardAdapter implements DashboardPort {
  final Map<String, List<DashboardTile>> _layouts = {};

  @override
  Future<Result<Map<String, List<DashboardTile>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    return Ok({
      for (final entry in _layouts.entries)
        entry.key: List<DashboardTile>.unmodifiable(entry.value),
    });
  }

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<DashboardTile> tiles,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    _layouts[dashboardId] = List<DashboardTile>.unmodifiable(tiles);
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    _layouts.remove(dashboardId);
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) async {
    context.throwIfCancelled();
    _layouts.clear();
    return const Ok(null);
  }
}
