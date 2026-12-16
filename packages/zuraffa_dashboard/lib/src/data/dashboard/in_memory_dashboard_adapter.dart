import 'package:zuraffa_core/zuraffa_core.dart';

import '../../domain/dashboard_port.dart';
import '../../domain/entities/dashboard_tile/dashboard_tile.dart';

/// The pure-Dart default [DashboardPort] (FR-005): an in-memory state
/// machine so the package runs and tests without any platform. Federated
/// platform packages replace it by registering their native platform in
/// `zuraffa_dashboard_platform_interface`; the module's
/// [ZfaPlatformPortRegistry] then builds the MethodChannel-backed port.
class InMemoryDashboardAdapter implements DashboardPort {
  final Map<String, List<DashboardTile>> _layouts = {};

  @override
  Future<Result<Map<String, List<DashboardTile>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(
    () async => {
      for (final entry in _layouts.entries)
        entry.key: List<DashboardTile>.unmodifiable(entry.value),
    },
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<DashboardTile> tiles,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(
    () async {
      _layouts[dashboardId] = List<DashboardTile>.unmodifiable(tiles);
    },
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(
    () async {
      _layouts.remove(dashboardId);
    },
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) =>
      const ZfaPlatformCallGuard().run(
        () async {
          _layouts.clear();
        },
        context: context,
      );

  /// Releases the in-memory layouts.
  @override
  Future<void> dispose() async {
    _layouts.clear();
  }
}
