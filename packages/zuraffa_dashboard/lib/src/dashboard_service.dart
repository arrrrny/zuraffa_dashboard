import 'package:zuraffa_core/zuraffa_core.dart';

import 'domain/dashboard_port.dart';
import 'domain/entities/dashboard/dashboard.dart';
import 'domain/entities/dashboard_tile/dashboard_tile.dart';
import 'domain/intents/dashboard_intents.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/usecases/dashboard/add_tile_usecase.dart';
import 'domain/usecases/dashboard/create_dashboard_usecase.dart';
import 'domain/usecases/dashboard/get_dashboard_usecase.dart';
import 'domain/usecases/dashboard/list_dashboards_usecase.dart';
import 'domain/usecases/dashboard/move_tile_usecase.dart';
import 'domain/usecases/dashboard/remove_tile_usecase.dart';
import 'domain/usecases/dashboard/resize_tile_usecase.dart';
import 'domain/usecases/dashboard/reset_dashboard_usecase.dart';
import 'domain/usecases/dashboard/save_dashboard_usecase.dart';

/// The dashboard facade (FR-004): every common journey one call away,
/// backed by the use cases. Constructed by [DashboardModule] with explicit
/// constructor-injected ports — there is no service locator.
final class DashboardService {
  DashboardService({
    required DashboardPort port,
    required DashboardRepository repository,
  }) : _port = port,
       _create = CreateDashboardUseCase(repository),
       _list = ListDashboardsUseCase(repository),
       _get = GetDashboardUseCase(repository),
       _save = SaveDashboardUseCase(repository, port),
       _addTile = AddTileUseCase(repository),
       _removeTile = RemoveTileUseCase(repository),
       _moveTile = MoveTileUseCase(repository),
       _resizeTile = ResizeTileUseCase(repository),
       _reset = ResetDashboardUseCase(repository, port);

  final DashboardPort _port;
  final CreateDashboardUseCase _create;
  final ListDashboardsUseCase _list;
  final GetDashboardUseCase _get;
  final SaveDashboardUseCase _save;
  final AddTileUseCase _addTile;
  final RemoveTileUseCase _removeTile;
  final MoveTileUseCase _moveTile;
  final ResizeTileUseCase _resizeTile;
  final ResetDashboardUseCase _reset;

  /// Creates and persists an empty board.
  Future<Result<Dashboard, AppFailure>> create({
    required String id,
    required String title,
    required String owner,
    required ZfaContext context,
  }) => _create.call(
    CreateDashboardIntent(id: id, title: title, owner: owner),
    context,
  );

  /// Lists the boards owned by [owner].
  Future<Result<List<Dashboard>, AppFailure>> list(
    String owner,
    ZfaContext context,
  ) => _list.call(ListDashboardsIntent(owner: owner), context);

  /// Loads the board with [id].
  Future<Result<Dashboard, AppFailure>> get(String id, ZfaContext context) =>
      _get.call(GetDashboardIntent(id: id), context);

  /// Persists the stored board through the repository and the port.
  Future<Result<void, AppFailure>> save(
    Dashboard dashboard,
    ZfaContext context,
  ) => _save.call(SaveDashboardIntent(dashboardId: dashboard.id), context);

  /// Appends [tile] to the board [dashboardId].
  Future<Result<Dashboard, AppFailure>> addTile(
    String dashboardId,
    DashboardTile tile,
    ZfaContext context,
  ) => _addTile.call(
    AddTileIntent(dashboardId: dashboardId, tile: tile.toJson()),
    context,
  );

  /// Removes the tile [tileId] from the board [dashboardId].
  Future<Result<Dashboard, AppFailure>> removeTile(
    String dashboardId,
    String tileId,
    ZfaContext context,
  ) => _removeTile.call(
    RemoveTileIntent(dashboardId: dashboardId, tileId: tileId),
    context,
  );

  /// Moves the tile [tileId] to [row]/[column].
  Future<Result<Dashboard, AppFailure>> moveTile(
    String dashboardId,
    String tileId, {
    required int row,
    required int column,
    required ZfaContext context,
  }) => _moveTile.call(
    MoveTileIntent(
      dashboardId: dashboardId,
      tileId: tileId,
      row: row,
      column: column,
    ),
    context,
  );

  /// Resizes the tile [tileId] to [rowSpan] x [colSpan].
  Future<Result<Dashboard, AppFailure>> resizeTile(
    String dashboardId,
    String tileId, {
    required int rowSpan,
    required int colSpan,
    required ZfaContext context,
  }) => _resizeTile.call(
    ResizeTileIntent(
      dashboardId: dashboardId,
      tileId: tileId,
      rowSpan: rowSpan,
      colSpan: colSpan,
    ),
    context,
  );

  /// Restores the board [dashboardId] to the owner's default template.
  Future<Result<Dashboard, AppFailure>> reset(
    String dashboardId,
    ZfaContext context,
  ) => _reset.call(ResetDashboardIntent(dashboardId: dashboardId), context);

  /// The persisted layouts mirrored through the port (diagnostics).
  Future<Result<Map<String, List<DashboardTile>>, AppFailure>> layouts(
    ZfaContext context,
  ) => _port.loadLayouts(context);
}
