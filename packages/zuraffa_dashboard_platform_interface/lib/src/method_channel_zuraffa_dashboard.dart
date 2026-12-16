import 'package:flutter/services.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'dashboard_platform_interface.dart';

/// The MethodChannel client half: what the native Kotlin/Swift plugins
/// implement. Platform packages typically re-export this as their
/// registration target so the channel name and protocol stay identical
/// across platforms (see contracts/method-channel-protocol.md).
class MethodChannelZuraffaDashboard extends ZuraffaDashboardPlatform {
  /// The shared channel — every platform package registers the same
  /// name (`zuraffa_dashboard`).
  static const MethodChannel channel = MethodChannel('zuraffa_dashboard');

  /// Runs [body] under the kernel's platform call guard (zuraffa_core#362)
  /// and normalizes every failure into the kernel union: a cancelled or
  /// expired context answers its typed abort failure, and a channel error
  /// keeps its dashboard taxonomy.
  Future<Result<T, AppFailure>> _guard<T>(
    Future<T> Function() body,
    ZfaContext context,
  ) => const ZfaPlatformCallGuard().run(() async {
    try {
      return await body();
    } on PlatformException catch (error) {
      throw DashboardPlatformFailures.fromPlatform(error);
    } on MissingPluginException catch (error) {
      throw AppFailure.unexpected(
        message: error.message ?? 'No native zuraffa_dashboard implementation',
        code: 'platform.unimplemented',
      );
    }
  }, context: context);

  @override
  Future<Result<Map<String, List<Object?>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) => _guard(() async {
    final raw = await channel.invokeMethod<Map<Object?, Object?>>(
      'loadLayouts',
    );
    return DashboardWire.decodeLayouts(raw);
  }, context);

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<Object?> tiles,
    ZfaContext context,
  ) => _guard(() async {
    await channel.invokeMethod<void>('saveLayout', [
      dashboardId,
      DashboardWire.encodeTiles(tiles),
    ]);
  }, context);

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) => _guard(() async {
    await channel.invokeMethod<void>('removeLayout', [dashboardId]);
  }, context);

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) =>
      _guard(() async {
        await channel.invokeMethod<void>('removeAll');
      }, context);
}
