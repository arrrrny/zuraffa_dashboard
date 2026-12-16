/// zuraffa_dashboard — typed, persistence-backed dashboard layouts for
/// the Zuraffa ecosystem.
///
/// Clean architecture end to end: Zuraffa entities
/// ([Dashboard], [DashboardTile], [TilePlacement]), a
/// [DashboardRepository] over Zuraffa datasources, nine business-logic
/// use cases, and a [DashboardService] facade composed by [DashboardModule]
/// with explicit constructor injection. Platform adapters
/// (zuraffa_dashboard_android/ios/macos) implement the [DashboardPort]
/// as federated siblings; without them layouts persist in memory for the
/// process lifetime.
///
/// Built on the Zuraffa v8 kernel (`zuraffa_core`).
///
/// ```dart
/// final module = DashboardModule();
/// final ctx = ZfaContext.root();
/// module.registerDescriptors(ZfaTypeRegistry());
/// await module.start(ctx);
/// final board = await module.service.create(
///   id: 'main', title: 'Main', owner: 'user-1', context: ctx,
/// );
/// ```
library;

export 'src/dashboard_service.dart';
export 'src/data/dashboard/in_memory_dashboard_adapter.dart';
export 'src/data/dashboard/method_channel_dashboard_adapter.dart';
export 'src/data/datasources/dashboard_store/in_memory_dashboard_store.dart';
export 'src/data/repositories/data_dashboard_repository.dart';
export 'src/di/dashboard_module.dart';
export 'src/domain/dashboard_port.dart';
export 'src/domain/entities/dashboard/dashboard.dart';
export 'src/domain/entities/dashboard_tile/dashboard_tile.dart';
export 'src/domain/entities/tile_placement/tile_placement.dart';
export 'src/domain/errors/dashboard_errors.dart';
export 'src/domain/intents/dashboard_intents.dart';
export 'src/domain/repositories/dashboard_repository.dart';
export 'src/domain/result_x.dart';
export 'src/domain/usecases/dashboard/add_tile_usecase.dart';
export 'src/domain/usecases/dashboard/create_dashboard_usecase.dart';
export 'src/domain/usecases/dashboard/get_dashboard_usecase.dart';
export 'src/domain/usecases/dashboard/list_dashboards_usecase.dart';
export 'src/domain/usecases/dashboard/move_tile_usecase.dart';
export 'src/domain/usecases/dashboard/remove_tile_usecase.dart';
export 'src/domain/usecases/dashboard/reset_dashboard_usecase.dart';
export 'src/domain/usecases/dashboard/resize_tile_usecase.dart';
export 'src/domain/usecases/dashboard/save_dashboard_usecase.dart';
