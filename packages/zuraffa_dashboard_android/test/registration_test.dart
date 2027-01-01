import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_dashboard_android/zuraffa_dashboard_android.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(DashboardWire.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('registerWith installs the MethodChannel platform implementation', () {
    ZuraffaDashboardAndroid.registerWith();

    expect(
      ZuraffaDashboardPlatform.instance,
      isA<MethodChannelZuraffaDashboard>(),
    );
  });

  test(
    'registerWith routes channel calls through the native channel',
    () async {
      final invocations = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        invocations.add(call);
        return <Object?, Object?>{
          'main': <Object?>[
            <Object?, Object?>{'id': 'tile.sales'},
          ],
        };
      });
      ZuraffaDashboardAndroid.registerWith();
      final platform =
          ZuraffaDashboardPlatform.instance as MethodChannelZuraffaDashboard;

      final raw = await platform.invoke('loadLayouts');

      expect(invocations, hasLength(1), reason: 'exactly one channel call');
      expect(invocations.single.method, 'loadLayouts');
      expect(invocations.single.arguments, isNull);
      expect((raw as Map<Object?, Object?>)['main'], hasLength(1));
    },
  );

  test('a native PlatformException maps to a DashboardChannelError', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'storage_full', message: 'disk full');
    });
    ZuraffaDashboardAndroid.registerWith();
    final platform =
        ZuraffaDashboardPlatform.instance as MethodChannelZuraffaDashboard;

    await expectLater(
      platform.invoke('loadLayouts'),
      throwsA(
        isA<DashboardChannelError>()
            .having((error) => error.code, 'code', 'storage_full')
            .having((error) => error.message, 'message', 'disk full'),
      ),
    );
  });

  test('a missing native plugin maps to the unimplemented code', () async {
    messenger.setMockMethodCallHandler(channel, null);
    ZuraffaDashboardAndroid.registerWith();
    final platform =
        ZuraffaDashboardPlatform.instance as MethodChannelZuraffaDashboard;

    await expectLater(
      platform.invoke('loadLayouts'),
      throwsA(
        isA<DashboardChannelError>().having(
          (error) => error.code,
          'code',
          'unimplemented',
        ),
      ),
    );
  });
}
