import 'dart:io';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

T _expectOk<T>(Result<T, AppFailure> result, String label) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => throw StateError(
    '$label: expected Ok, got Err(${failure.code}: ${failure.message})',
  ),
};

AppFailure _expectErr<T>(Result<T, AppFailure> result, String label) =>
    switch (result) {
      Err<T, AppFailure>(:final failure) => failure,
      Ok<T, AppFailure>(:final value) => throw StateError(
        '$label: expected Err, got Ok($value)',
      ),
    };

void _assert(bool condition, String message) {
  if (!condition) {
    throw StateError('Assertion failed: $message');
  }
}

final class _ProbePlatform extends ZuraffaDashboardPlatform {}

Future<void> main() async {
  try {
    final ctx = ZfaContext.root();

    // REQ-09: Platform contract, default instance, registry, error mapping.
    final defaults = DefaultZuraffaDashboardPlatform();
    final empty = _expectOk(
      await defaults.loadLayouts(ctx),
      'default.loadLayouts',
    );
    _assert(empty.isEmpty, 'default loadLayouts should be empty');
    _expectOk(
      await defaults.saveLayout('main', const [], ctx),
      'default.saveLayout',
    );
    _expectOk(await defaults.removeLayout('main', ctx), 'default.removeLayout');
    _expectOk(await defaults.removeAll(ctx), 'default.removeAll');

    final cancelledToken = CancellationToken()..cancel('offline test');
    final cancelledCtx = ZfaContext.root(cancellation: cancelledToken);
    final aborted = _expectErr(
      await defaults.loadLayouts(cancelledCtx),
      'default.cancelled',
    );
    _assert(
      aborted is CancelledFailure,
      'cancelled must return CancelledFailure',
    );

    final probe = _ProbePlatform();
    ZuraffaDashboardPlatform.verifyToken(probe);
    ZuraffaDashboardPlatform.instance = probe;
    _assert(
      identical(ZuraffaDashboardPlatform.instance, probe),
      'instance getter should return registered probe',
    );
    await zuraffaDashboardPlatforms.resetForTesting();
    _assert(
      ZuraffaDashboardPlatform.instance is DefaultZuraffaDashboardPlatform,
      'resetForTesting should restore DefaultZuraffaDashboardPlatform',
    );

    const channelError = DashboardChannelError('storage_full', 'no space');
    final mapped = DashboardPlatformFailures.fromCode(
      channelError.code,
      message: channelError.message,
    );
    _assert(mapped is StorageFailure, 'storage_full maps to StorageFailure');
    _assert(mapped.code == 'platform.storage_full', 'vendor code preserved');
    _assert(
      DashboardPlatformFailures.fromCode('unimplemented') is NotFoundFailure,
      'unimplemented maps to NotFoundFailure',
    );
    stdout.writeln('[PASS] REQ-09: Platform Contract & Default Instance');

    // REQ-10: MethodChannelZuraffaDashboard & DashboardWire.
    final tile = <String, Object?>{
      'id': 'tile.1',
      'type': 'stat',
      'title': 'Revenue',
      'placement': {'row': 0, 'column': 0, 'rowSpan': 1, 'colSpan': 1},
      'enabled': true,
      'config': {'value': '42'},
    };
    final encoded = DashboardWire.encodeTiles([tile]);
    final decoded = DashboardWire.decodeLayouts({'main': encoded});
    _assert(decoded['main']?.length == 1, 'wire decode preserves tile count');

    final store = <String, List<Object?>>{};
    var mode = 'ok';
    final methods = <String>[];
    final client = MethodChannelZuraffaDashboard(
      invoke: (method, [arguments]) async {
        methods.add(method);
        if (mode == 'error') {
          throw const DashboardChannelError('permission_denied', 'denied');
        }
        if (mode == 'malformed') {
          return 'not-a-map';
        }
        switch (method) {
          case 'loadLayouts':
            return Map<String, List<Object?>>.from(store);
          case 'saveLayout':
            final args = arguments! as List<Object?>;
            store[args[0]! as String] = args[1]! as List<Object?>;
            return null;
          case 'removeLayout':
            final args = arguments! as List<Object?>;
            store.remove(args[0]! as String);
            return null;
          case 'removeAll':
            store.clear();
            return null;
          default:
            throw DashboardChannelError('unimplemented', method);
        }
      },
    );

    _expectOk(
      await client.saveLayout('main', encoded, ctx),
      'client.saveLayout',
    );
    final loaded = _expectOk(
      await client.loadLayouts(ctx),
      'client.loadLayouts',
    );
    _assert(loaded['main']?.length == 1, 'client round-trip preserves tile');
    _expectOk(await client.removeLayout('main', ctx), 'client.removeLayout');
    _expectOk(await client.removeAll(ctx), 'client.removeAll');
    _assert(
      methods.join(',') == 'saveLayout,loadLayouts,removeLayout,removeAll',
      'canonical method names used in order',
    );

    mode = 'error';
    final denied = _expectErr(await client.loadLayouts(ctx), 'client.denied');
    _assert(denied is PolicyDeniedFailure, 'permission_denied mapped');

    mode = 'malformed';
    final bad = _expectErr(await client.loadLayouts(ctx), 'client.malformed');
    _assert(bad is UnexpectedFailure, 'malformed payload mapped');

    stdout.writeln('[PASS] REQ-10: MethodChannel Client & Wire Format');
    stdout.writeln('ALL CHECKS PASSED (2/2)');
  } catch (error, stackTrace) {
    stderr.writeln('FAIL: $error');
    stderr.writeln(stackTrace);
    exitCode = 1;
  }
}
