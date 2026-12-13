import 'package:zuraffa_core/zuraffa_core.dart';

import '../dashboard_service.dart';
import '../data/dashboard/in_memory_dashboard_adapter.dart';
import '../data/datasources/dashboard/dashboard_datasource.dart';
import '../data/datasources/dashboard_store/in_memory_dashboard_store.dart';
import '../data/repositories/data_dashboard_repository.dart';
import '../domain/dashboard_port.dart';
import '../domain/entities/dashboard/dashboard.dart';
import '../domain/repositories/dashboard_repository.dart';

/// Optional factory installed by a federated platform package so apps get
/// real on-device layout persistence without wiring the adapter by hand.
///
/// `zuraffa_dashboard_android` / `_ios` / `_macos` call
/// [setPlatformDashboardPortFactory] from their `registerWith()` (which
/// Flutter runs when the app starts). Until one does, the package stays
/// pure Dart and defaults to [InMemoryDashboardAdapter] — so it tests
/// without a platform (FR-005) and consumers can still inject a custom
/// [DashboardPort].
DashboardPort? Function()? _platformDashboardPortFactory;

/// Called by a platform package at registration time to supply the real
/// [DashboardPort] (bridged onto its native `ZuraffaDashboardPlatform`).
void setPlatformDashboardPortFactory(DashboardPort Function()? factory) {
  _platformDashboardPortFactory = factory;
}

/// The default [DashboardPort] when the caller injects none: the platform
/// package's real adapter if one registered, otherwise the in-memory
/// default.
DashboardPort _defaultDashboardPort() =>
    _platformDashboardPortFactory?.call() ?? InMemoryDashboardAdapter();

/// The dashboard composition unit (FR-004): a [ZfaModule] that owns the
/// object graph and the kernel lifecycle.
///
/// Every dependency is constructor-injected or defaulted here; there is no
/// `GetIt` / service locator. A module is a descriptor, not a locator: it
/// registers its entity descriptors (phase 1), contributes kernel-level
/// adapters (phase 2), and starts/stops the object graph (phase 3/teardown).
final class DashboardModule implements ZfaModule {
  /// Builds the graph, defaulting each collaborator.
  ///
  /// Pass at most one of [repository] and [dataSource]: when both are given
  /// the injected [repository] wins and [dataSource] is ignored, so the
  /// constructor asserts the pair apart instead of silently dropping one.
  DashboardModule({
    DashboardPort? port,
    DashboardRepository? repository,
    DashboardDataSource? dataSource,
  }) : assert(
         repository == null || dataSource == null,
         'Pass repository or dataSource, not both: repository wins.',
       ),
       _port = port ?? _defaultDashboardPort(),
       _dataSource =
           dataSource ?? InMemoryDashboardDataSource(InMemoryDashboardStore()) {
    _repository = repository ?? DataDashboardRepository(_dataSource);
    _service = DashboardService(port: _port, repository: _repository);
  }

  /// Stable unique module identifier.
  static const String moduleId = 'zuraffa_dashboard';

  final DashboardPort _port;
  final DashboardDataSource _dataSource;
  late final DashboardRepository _repository;
  late final DashboardService _service;

  bool _started = false;

  @override
  String get id => moduleId;

  @override
  Set<String> get dependsOn => const <String>{};

  /// The injected (or defaulted) persistence port.
  DashboardPort get port => _port;

  /// The composed repository.
  DashboardRepository get repository => _repository;

  /// The composed facade.
  DashboardService get service => _service;

  /// Whether [start] ran and [stop] has not.
  bool get isStarted => _started;

  /// Phase 1: registers this module's entity descriptors before the store
  /// is built, so a recovered record's type is already known.
  @override
  void registerDescriptors(ZfaTypeRegistry registry) {
    registry.register(Dashboard.descriptor);
  }

  /// Phase 2: this module owns no kernel store adapter, failure classifier
  /// or reaction yet — its persistence is the injected [DashboardPort], not
  /// the durable store. The hook is implemented so a future adapter lands
  /// without changing the module's shape.
  @override
  void configure(ZfaBootstrapBuilder builder) {}

  /// Phase 3: async startup. Idempotent; nothing to acquire yet.
  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    context.throwIfCancelled();
    _started = true;
    return const Ok(null);
  }

  /// Reverse-order, idempotent shutdown. Never throws.
  @override
  Future<void> stop() async {
    _started = false;
  }
}
