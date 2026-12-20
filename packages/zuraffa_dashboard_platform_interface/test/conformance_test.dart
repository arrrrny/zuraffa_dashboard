import 'package:test/test.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

/// A module startable in isolation: the suite needs one teardown to prove.
final class _PlatformModule extends ZfaModule {
  @override
  String get id => 'zuraffa_dashboard_platform';
}

/// Drives the platform contract through the conformance suite
/// (zuraffa_core#362): registration, cancellation, the error taxonomy and
/// teardown are pinned once in the kernel, and this subject supplies only
/// the dashboard-specific wiring.
final class _DashboardPlatformSubject implements ZfaPlatformConformanceSubject {
  /// One module instance, so the suite's start and repeated stops hit the
  /// same object: a fresh instance per access would make the teardown check
  /// vacuous.
  final _PlatformModule _module = _PlatformModule();

  late final MethodChannelZuraffaDashboard _platform =
      MethodChannelZuraffaDashboard(
        invoke: (method, [arguments]) async => <Object?, Object?>{},
      );

  @override
  String get name => 'zuraffa_dashboard';

  @override
  ZfaModule get module => _module;

  @override
  ZfaContext liveContext() => ZfaContext.root();

  @override
  ZfaContext cancelledContext() {
    final token = CancellationToken()..cancel('conformance');
    return ZfaContext.root(cancellation: token);
  }

  @override
  Future<Result<Object?, AppFailure>> invoke(ZfaContext context) async {
    final result = await _platform.loadLayouts(context);
    return result.map<Object?>((layouts) => layouts);
  }

  @override
  Map<Object, String> get platformErrors => <Object, String>{
    StateError('native'): zfaPlatformNativeErrorCode,
    AppFailure.storage(message: 'disk', code: 'platform.storage'):
        'platform.storage',
  };

  @override
  ZfaPlatformPort? registerWith() {
    ZuraffaDashboardPlatform.instance = _platform;
    return zuraffaDashboardPlatforms.port;
  }

  @override
  int get liveResourceCount => 0;
}

void main() {
  tearDown(() => zuraffaDashboardPlatforms.resetForTesting());

  const harness = ZfaConformanceHarness(
    group: group,
    test: test,
    expectEqual: expect,
    fail: fail,
    addTearDown: addTearDown,
  );

  ZfaPlatformConformanceSuite(
    harness: harness,
    subject: _DashboardPlatformSubject(),
  ).run();
}
