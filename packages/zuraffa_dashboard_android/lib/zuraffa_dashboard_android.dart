import 'package:flutter/services.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

/// The android entrypoint: registers the MethodChannel implementation in the
/// shared platform registry, so `MethodChannelDashboardAdapter` routes to the
/// native plugin and any app depending on this package gets on-device layout
/// persistence by default.
class ZuraffaDashboardAndroid {
  static void registerWith() {
    ZuraffaDashboardPlatform.instance = MethodChannelZuraffaDashboard(
      invoke: _invoke,
    );
  }

  static const MethodChannel _channel = MethodChannel(
    DashboardWire.channelName,
  );

  /// Normalizes this platform's channel errors into the interface's
  /// Flutter-free [DashboardChannelError].
  static Future<Object?> _invoke(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<Object?>(method, arguments);
    } on PlatformException catch (error) {
      throw DashboardChannelError(error.code, error.message);
    } on MissingPluginException catch (error) {
      throw DashboardChannelError('unimplemented', error.message);
    }
  }
}
