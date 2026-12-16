import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

import '../dashboard_service.dart';
import '../data/dashboard/in_memory_dashboard_adapter.dart';
import '../data/dashboard/method_channel_dashboard_adapter.dart';
import '../data/datasources/dashboard/dashboard_datasource.dart';
import '../data/datasources/dashboard_store/in_memory_dashboard_store.dart';
import '../data/repositories/data_dashboard_repository.dart';
import '../domain/dashboard_port.dart';
import '../domain/entities/dashboard/dashboard.dart';
import '../domain/repositories/dashboard_repository.dart';

/// The app-facing [DashboardPort] registry (zuraffa_core#362): one typed
/// slot, a lazy factory and a resettable lifecycle. It replaces the old
/// global mutable factory, so state never leaks across tests or profiles:
/// a test calls `dashboardPorts.resetForTesting()` in its teardown.
///
/// Federated platform packages no longer call into this package. Their
/// `registerWith()` registers the native implementation in
/// `zuraffaDashboardPlatforms` (the `zuraffa_dashboard_platform_interface`
/// registry), and this registry's factory then builds the MethodChannel
/// bridge on first read; until one registers, it answers the pure-Dart
/// [InMemoryDashboardAdapter].
final ZfaPlatformPortRegistry<DashboardPort> dashboardPorts =
    ZfaPlatformPortRegistry<DashboardPort>(_createDefaultDashboardPort);

DashboardPort _createDefaultDashboardPort() =>
    ZuraffaDashboardPlatform.instance is DefaultZuraffaDashboardPlatform
    ? InMemoryDashboardAdapter()
    : MethodChannelDashboardAdapter();

/// The default [DashboardPort] when the caller injects none: the platform
/// package's real adapter if one registered, otherwise the in-memory
/// default.
DashboardPort _defaultDashboardPort() => dashboardPorts.port;

/// The dashboard composition unit (FR-004): a [ZfaModule] that owns the
/// object graph and the kernel lifecycle.
///
/// Every dependency is constructor-injected or defaulted here; there is no
/// `GetIt` / service locator. A module is a descriptor, not a locator: it
/// registers its entity descriptors (phase 1), contributes kernel-level
/// adapters (phase 2), and starts/stops the object graph (phase 3/teardown).
final class DashboardModule extends ZfaModule {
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
       _ownsPort = port == null,
       _dataSource =
           dataSource ?? InMemoryDashboardDataSource(InMemoryDashboardStore()) {
    _repository = repository ?? DataDashboardRepository(_dataSource);
    _service = DashboardService(port: _port, repository: _repository);
  }

  /// Stable unique module identifier.
  static const String moduleId = 'zuraffa_dashboard';

  final DashboardPort _port;
  final bool _ownsPort;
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
  ///
  /// Guarded (zuraffa_core#362): a cancelled or expired context answers its
  /// typed abort failure as `Err(AppFailure)` instead of escaping as an
  /// uncaught [ZfaContextAbortedException] from a [Result]-returning method.
  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) =>
      const ZfaPlatformCallGuard().run(() async {
        _started = true;
      }, context: context);

  /// Reverse-order, idempotent shutdown. When the module created its port,
  /// the registry releases it (disposes it and forgets it) so a later module
  /// starts from a fresh one; an injected port is left to the caller that
  /// owns it. Never throws.
  @override
  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    if (_ownsPort) await dashboardPorts.resetForTesting();
  }
}
