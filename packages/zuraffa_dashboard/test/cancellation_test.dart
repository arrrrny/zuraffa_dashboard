import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';

/// A context whose cancellation has already been requested.
ZfaContext cancelledContext() {
  final token = CancellationToken()..cancel('test');
  return ZfaContext.root(cancellation: token);
}

Dashboard sampleDashboard() => Dashboard.fromTrusted(
  id: 'main',
  title: 'Main',
  owner: 'user-1',
  tiles: const [],
  isDefault: false,
);

/// Regression for zuraffa_core#362: every `Future<Result<…, AppFailure>>`
/// method answers the typed abort failure on a cancelled context instead of
/// letting `ZfaContextAbortedException` escape uncaught.
void main() {
  group('cancellation is a typed Err, never a throw', () {
    test('DashboardModule.start answers the abort failure', () async {
      final module = DashboardModule();
      final result = await module.start(cancelledContext());
      expect(result.isOk, isFalse);
      expect(result.errorOrNull, isA<CancelledFailure>());
      expect(module.isStarted, isFalse, reason: 'the body never ran');
    });

    test('InMemoryDashboardDataSource answers the abort failure', () async {
      final source = InMemoryDashboardDataSource(InMemoryDashboardStore());
      final c = cancelledContext();
      final results = <Result<Object?, AppFailure>>[
        await source.get('main', c),
        await source.getList(null, c),
        await source.update(sampleDashboard(), c),
        await source.create(sampleDashboard(), c),
      ];
      for (final result in results) {
        expect(result.isOk, isFalse);
        expect(result.errorOrNull, isA<CancelledFailure>());
      }
    });

    test('InMemoryDashboardAdapter answers the abort failure', () async {
      final adapter = InMemoryDashboardAdapter();
      final c = cancelledContext();
      final results = <Result<Object?, AppFailure>>[
        await adapter.loadLayouts(c),
        await adapter.saveLayout('main', const [], c),
        await adapter.removeLayout('main', c),
        await adapter.removeAll(c),
      ];
      for (final result in results) {
        expect(result.isOk, isFalse);
        expect(result.errorOrNull, isA<CancelledFailure>());
      }
    });
  });
}
