import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard_android/zuraffa_dashboard_android.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

const MethodChannel _kChannel = MethodChannel(DashboardWire.channelName);

T _expectOk<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => fail(
    'Expected Ok, got Err(${failure.code}: ${failure.message})',
  ),
};

AppFailure _expectErr<T>(Result<T, AppFailure> result) => switch (result) {
  Err<T, AppFailure>(:final failure) => failure,
  Ok<T, AppFailure>(:final value) => fail('Expected Err, got Ok($value)'),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_kChannel, null);
    await zuraffaDashboardPlatforms.resetForTesting();
  });

  test(
    'REQ-11 (android): ZuraffaDashboardAndroid offline round-trip',
    () async {
      final storage = <String, List<Object?>>{};
      var mode = 'ok';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_kChannel, (call) async {
            if (mode == 'platform-error') {
              throw PlatformException(
                code: 'storage_full',
                message: 'disk full',
              );
            }
            if (mode == 'missing-plugin') {
              throw MissingPluginException(call.method);
            }
            switch (call.method) {
              case 'loadLayouts':
                return Map<String, List<Object?>>.from(storage);
              case 'saveLayout':
                final args = call.arguments as List<Object?>;
                storage[args[0]! as String] = args[1]! as List<Object?>;
                return null;
              case 'removeLayout':
                final args = call.arguments as List<Object?>;
                storage.remove(args[0]! as String);
                return null;
              case 'removeAll':
                storage.clear();
                return null;
              default:
                throw MissingPluginException(call.method);
            }
          });

      ZuraffaDashboardAndroid.registerWith();
      expect(
        ZuraffaDashboardPlatform.instance,
        isA<MethodChannelZuraffaDashboard>(),
      );

      final ctx = ZfaContext.root();
      final platform = ZuraffaDashboardPlatform.instance;
      const tiles = <Object?>[
        {'id': 'tile.android', 'type': 'stat'},
      ];

      _expectOk(await platform.saveLayout('main', tiles, ctx));
      final loaded = _expectOk(await platform.loadLayouts(ctx));
      expect(loaded['main'], hasLength(1));
      _expectOk(await platform.removeLayout('main', ctx));
      expect(_expectOk(await platform.loadLayouts(ctx)), isEmpty);
      _expectOk(await platform.saveLayout('main', tiles, ctx));
      _expectOk(await platform.removeAll(ctx));
      expect(_expectOk(await platform.loadLayouts(ctx)), isEmpty);

      mode = 'platform-error';
      final storageErr = _expectErr(await platform.loadLayouts(ctx));
      expect(storageErr, isA<StorageFailure>());
      expect(storageErr.code, 'platform.storage_full');

      mode = 'missing-plugin';
      final missingErr = _expectErr(await platform.loadLayouts(ctx));
      expect(missingErr, isA<NotFoundFailure>());
      expect(missingErr.code, 'platform.unimplemented');

      // ignore: avoid_print
      print(
        '[PASS] REQ-11 (android): ZuraffaDashboardAndroid offline round-trip',
      );
      // ignore: avoid_print
      print('ALL CHECKS PASSED (1/1)');
    },
  );
}
