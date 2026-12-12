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

  /// Runs [body] and normalizes every failure into the kernel union.
  Future<Result<T, AppFailure>> _guard<T>(Future<T> Function() body) async {
    try {
      return Ok(await body());
    } on ZfaContextAbortedException catch (aborted) {
      return Err(aborted.failure);
    } on AppFailure catch (failure) {
      return Err(failure);
    } on PlatformException catch (error) {
      return Err(DashboardPlatformFailures.fromPlatform(error));
    } on MissingPluginException catch (error) {
      return Err(
        AppFailure.unexpected(
          message:
              error.message ?? 'No native zuraffa_dashboard implementation',
          code: 'platform.unimplemented',
        ),
      );
    } on Object catch (error) {
      return Err(AppFailure.unexpected(message: '$error'));
    }
  }

  @override
  Future<Result<Map<String, List<Object?>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) => _guard(() async {
    context.throwIfCancelled();
    final raw = await channel.invokeMethod<Map<Object?, Object?>>(
      'loadLayouts',
    );
    return DashboardWire.decodeLayouts(raw);
  });

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<Object?> tiles,
    ZfaContext context,
  ) => _guard(() async {
    context.throwIfCancelled();
    await channel.invokeMethod<void>('saveLayout', [
      dashboardId,
      DashboardWire.encodeTiles(tiles),
    ]);
  });

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) => _guard(() async {
    context.throwIfCancelled();
    await channel.invokeMethod<void>('removeLayout', [dashboardId]);
  });

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) =>
      _guard(() async {
        context.throwIfCancelled();
        await channel.invokeMethod<void>('removeAll');
      });
}
