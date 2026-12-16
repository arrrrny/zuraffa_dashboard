import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

const kMain = 'main';
const kTile = 'tile.sales';

ZfaContext ctx() => ZfaContext.root();

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => fail('expected Ok, got Err($failure)'),
};

AppFailure failureOf<T>(Result<T, AppFailure> result) => switch (result) {
  Err<T, AppFailure>(:final failure) => failure,
  Ok<T, AppFailure>(:final value) => fail('expected Err, got Ok($value)'),
};

/// Feature `001-v6-dashboard-migration` — the native contract (FR-006):
/// the default instance safety, the MethodChannel protocol, and the port
/// bridge.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('default platform instance (FR-006)', () {
    test('loadLayouts on the default instance returns an empty map', () async {
      final platform = DefaultZuraffaDashboardPlatform();
      final layouts = valueOf(await platform.loadLayouts(ctx()));
      expect(
        layouts,
        isEmpty,
        reason: 'no platform package registered -> nothing persisted',
      );
    });

    test('default instance writes complete without error (no-ops)', () async {
      final platform = DefaultZuraffaDashboardPlatform();
      final c = ctx();
      expect((await platform.saveLayout(kMain, const [], c)).isOk, isTrue);
      expect((await platform.removeLayout(kMain, c)).isOk, isTrue);
      expect((await platform.removeAll(c)).isOk, isTrue);
      expect(
        valueOf(await platform.loadLayouts(c)),
        isEmpty,
        reason: 'writes stay no-ops on the default instance',
      );
    });

    test('default instance honors a cancelled context', () async {
      final token = CancellationToken()..cancel('test');
      final c = ZfaContext.root(cancellation: token);
      final platform = DefaultZuraffaDashboardPlatform();

      expect(
        failureOf(await platform.loadLayouts(c)),
        isA<CancelledFailure>(),
        reason: 'the abort answers a typed failure, never a silent Ok',
      );
      expect(
        failureOf(await platform.saveLayout(kMain, const [], c)),
        isA<CancelledFailure>(),
      );
      expect(
        failureOf(await platform.removeLayout(kMain, c)),
        isA<CancelledFailure>(),
      );
      expect(failureOf(await platform.removeAll(c)), isA<CancelledFailure>());
    });
  });

  group('method channel (FR-006)', () {
    test('loadLayouts decodes the wire map into per-id tile lists', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannelZuraffaDashboard.channel, (
            call,
          ) async {
            expect(call.method, 'loadLayouts', reason: 'the documented method');
            return {
              kMain: [
                {
                  'id': kTile,
                  'type': 'chart.sales',
                  'title': 'Sales',
                  'placement': {
                    'row': 0,
                    'column': 0,
                    'rowSpan': 1,
                    'colSpan': 2,
                  },
                  'enabled': true,
                  'config': {'metric': 'revenue'},
                },
              ],
            };
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              MethodChannelZuraffaDashboard.channel,
              null,
            );
      });

      final platform = MethodChannelZuraffaDashboard();
      final layouts = valueOf(await platform.loadLayouts(ctx()));
      expect(layouts[kMain], hasLength(1), reason: 'the layout is decoded');
      expect(
        (layouts[kMain]!.first as Map)['id'],
        kTile,
        reason: 'the wire tile survives the trip',
      );
    });

    test(
      'saveLayout sends the documented method with [id, tiles] args',
      () async {
        var receivedMethod = '';
        var receivedArgs = <Object?>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(MethodChannelZuraffaDashboard.channel, (
              call,
            ) async {
              receivedMethod = call.method;
              receivedArgs = call.arguments as List<Object?>;
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(
                MethodChannelZuraffaDashboard.channel,
                null,
              );
        });

        final platform = MethodChannelZuraffaDashboard();
        expect(
          (await platform.saveLayout(kMain, const [
            {
              'id': kTile,
              'type': 'chart.sales',
              'title': 'Sales',
              'placement': {'row': 0, 'column': 0, 'rowSpan': 1, 'colSpan': 1},
              'enabled': true,
              'config': <String, Object?>{},
            },
          ], ctx())).isOk,
          isTrue,
        );

        expect(receivedMethod, 'saveLayout', reason: 'the documented method');
        expect(
          receivedArgs,
          hasLength(2),
          reason: '[id, tiles] travel as a pair',
        );
        expect(receivedArgs.first, kMain, reason: 'the dashboard id leads');
        final wireTiles = receivedArgs.last as List<Object?>;
        expect(
          (wireTiles.first as Map)['id'],
          kTile,
          reason: 'the wire tiles are forwarded untouched',
        );
      },
    );

    test('a malformed wire payload answers a typed failure', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            MethodChannelZuraffaDashboard.channel,
            (call) async => {kMain: 'not-a-tile-list'},
          );
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              MethodChannelZuraffaDashboard.channel,
              null,
            );
      });

      final failure = failureOf(
        await MethodChannelZuraffaDashboard().loadLayouts(ctx()),
      );
      expect(
        failure,
        isA<UnexpectedFailure>(),
        reason: 'a decode TypeError is normalized into the kernel union',
      );
    });

    test('removeLayout/removeAll send their methods; PlatformException maps to a typed failure', () async {
      final methods = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannelZuraffaDashboard.channel, (
            call,
          ) async {
            methods.add(call.method);
            if (call.method == 'removeLayout' &&
                (call.arguments as List<Object?>).first == 'boom') {
              throw PlatformException(code: 'storage_full');
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              MethodChannelZuraffaDashboard.channel,
              null,
            );
      });

      final platform = MethodChannelZuraffaDashboard();
      final c = ctx();
      expect((await platform.removeLayout(kMain, c)).isOk, isTrue);
      expect((await platform.removeAll(c)).isOk, isTrue);
      expect(methods, [
        'removeLayout',
        'removeAll',
      ], reason: 'the documented method names travel in order');

      final failure = failureOf(await platform.removeLayout('boom', c));
      expect(
        failure,
        isA<StorageFailure>(),
        reason: 'a native storage error maps onto the kernel union',
      );
      expect(
        failure.code,
        'platform.storage_full',
        reason: 'the vendor code is preserved',
      );
    });
  });

  group('failure taxonomy and the platform registry (zuraffa_core#362)', () {
    test('every native error class maps to its kernel variant', () {
      AppFailure mapped(String code) =>
          DashboardPlatformFailures.fromPlatform(PlatformException(code: code));

      expect(mapped('permission'), isA<PolicyDeniedFailure>());
      expect(mapped('permission_denied'), isA<PolicyDeniedFailure>());
      expect(mapped('unauthorized'), isA<UnauthenticatedFailure>());
      expect(mapped('unauthenticated'), isA<UnauthenticatedFailure>());
      expect(mapped('storage'), isA<StorageFailure>());
      expect(mapped('storage_full'), isA<StorageFailure>());
      expect(mapped('disk_full'), isA<StorageFailure>());
      expect(mapped('timeout'), isA<TimeoutFailure>());
      expect(mapped('something_else'), isA<UnexpectedFailure>());
    });

    test('the instance setter verifies the token and registers the port', () {
      final registered = _RegisteredPlatform();
      ZuraffaDashboardPlatform.instance = registered;
      addTearDown(zuraffaDashboardPlatforms.resetForTesting);
      expect(
        ZuraffaDashboardPlatform.instance,
        same(registered),
        reason: 'the setter stores the implementation in the registry',
      );
      expect(
        () => ZuraffaDashboardPlatform.instance = _ImpostorPlatform(),
        throwsAssertionError,
        reason: 'a foreign token is rejected, never silently installed',
      );
    });
  });
}

/// A well-formed platform implementation (it carries the private token).
final class _RegisteredPlatform extends ZuraffaDashboardPlatform {}

/// A foreign implementation: it satisfies the interface but was constructed
/// with a different [PlatformInterface] token.
final class _ImpostorPlatform extends PlatformInterface
    implements ZuraffaDashboardPlatform {
  _ImpostorPlatform() : super(token: Object());

  @override
  Future<Result<Map<String, List<Object?>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) async => const Ok(<String, List<Object?>>{});

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<Object?> tiles,
    ZfaContext context,
  ) async => const Ok(null);

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) async => const Ok(null);

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) async =>
      const Ok(null);

  @override
  Future<void> dispose() async {}
}
