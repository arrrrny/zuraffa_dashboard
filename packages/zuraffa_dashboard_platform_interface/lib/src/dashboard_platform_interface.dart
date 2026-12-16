import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// The native contract every zuraffa_dashboard platform package
/// implements: load/save/remove dashboard layouts keyed by dashboard id
/// (see contracts/method-channel-protocol.md).
///
/// The channel protocol (method → arguments → result):
/// - `loadLayouts` → none → `Map<Object?, Object?>` dashboardId → tile list.
/// - `saveLayout` → `[String dashboardId, List<Map> tiles]` → void.
/// - `removeLayout` → `[String dashboardId]` → void (no-op when absent).
/// - `removeAll` → none → void.
///
/// Every method takes the caller's [ZfaContext] last and answers a
/// [Result]: a native [PlatformException] is mapped onto a typed
/// [AppFailure] by the channel driver, never rethrown raw.
abstract class ZuraffaDashboardPlatform extends PlatformInterface
    implements ZfaPlatformPort {
  /// Constructs a platform interface.
  ZuraffaDashboardPlatform() : super(token: _token);

  static final Object _token = Object();

  /// The current implementation: the registry's cached port (the safe
  /// [DefaultZuraffaDashboardPlatform] until a platform package registers).
  static ZuraffaDashboardPlatform get instance =>
      zuraffaDashboardPlatforms.port;

  /// Platform packages register their native implementation here.
  static set instance(ZuraffaDashboardPlatform value) {
    PlatformInterface.verifyToken(value, _token);
    zuraffaDashboardPlatforms.register(value);
  }

  /// Returns every persisted layout (dashboardId → tile list). An empty
  /// map means nothing persisted.
  Future<Result<Map<String, List<Object?>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) {
    throw UnimplementedError('loadLayouts() has not been implemented.');
  }

  /// Persists [tiles] as the layout of [dashboardId], overwriting any
  /// previous layout for that id atomically.
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<Object?> tiles,
    ZfaContext context,
  ) {
    throw UnimplementedError('saveLayout() has not been implemented.');
  }

  /// Removes the layout of [dashboardId]; a no-op when absent.
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) {
    throw UnimplementedError('removeLayout() has not been implemented.');
  }

  /// Removes every persisted layout.
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) {
    throw UnimplementedError('removeAll() has not been implemented.');
  }

  /// Releases every resource this platform holds. Idempotent and never
  /// throws (zuraffa_core#362); implementations with native handles
  /// override it.
  @override
  Future<void> dispose() async {}
}

/// The typed, resettable platform registry (zuraffa_core#362): one slot, a
/// lazy factory and a lifecycle, replacing the hand-rolled mutable global
/// each federated package used to grow.
///
/// Platform packages register into it from `registerWith()`; tests reset it
/// with [ZfaPlatformPortRegistry.resetForTesting] so state never leaks
/// across tests or profiles.
final ZfaPlatformPortRegistry<ZuraffaDashboardPlatform>
zuraffaDashboardPlatforms =
    ZfaPlatformPortRegistry<ZuraffaDashboardPlatform>(
      DefaultZuraffaDashboardPlatform.new,
    );

/// The fallback used when no platform package registered — answers every
/// call safely (empty layouts, no-op writes). This makes the interface
/// safe to depend on before a platform package loads (tests, pure-Dart
/// hosts), mirroring the sibling packages' defaults.
class DefaultZuraffaDashboardPlatform extends ZuraffaDashboardPlatform {
  /// The context's abort failure, or `null` when it is still live.
  static AppFailure? _abort(ZfaContext context) => context.abortFailure;

  @override
  Future<Result<Map<String, List<Object?>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) async {
    final failure = _abort(context);
    if (failure != null) return Err(failure);
    return const Ok(<String, List<Object?>>{});
  }

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<Object?> tiles,
    ZfaContext context,
  ) async {
    final failure = _abort(context);
    if (failure != null) return Err(failure);
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) async {
    final failure = _abort(context);
    if (failure != null) return Err(failure);
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) async {
    final failure = _abort(context);
    if (failure != null) return Err(failure);
    return const Ok(null);
  }
}

/// Maps native channel errors onto the kernel's typed [AppFailure] union.
///
/// The vendor code is preserved in the failure's `code` as
/// `platform.<vendorCode>` so a host can still branch on the native error
/// while the type stays a kernel variant.
abstract final class DashboardPlatformFailures {
  /// Normalizes [error] from the method channel.
  static AppFailure fromPlatform(PlatformException error) {
    final message =
        error.message ?? 'Native dashboard call failed (${error.code})';
    final code = 'platform.${error.code}';
    return switch (error.code) {
      'permission' || 'permission_denied' => AppFailure.policyDenied(
        message: message,
        code: code,
      ),
      'unauthorized' || 'unauthenticated' => AppFailure.unauthenticated(
        message: message,
        code: code,
      ),
      'storage' ||
      'storage_full' ||
      'disk_full' => AppFailure.storage(message: message, code: code),
      'timeout' => AppFailure.timeout(message: message, code: code),
      _ => AppFailure.unexpected(message: message, code: code),
    };
  }
}

/// Wire shape helpers shared by the channel driver and the port bridge.
///
/// Layouts travel as JSON maps of the persisted dashboard:
/// `{dashboardId: [tile, …]}` with tiles serialized through their
/// generated `toJson` (fields: id, type, title, placement, enabled,
/// config). Unknown/extra fields forward untouched (forward compat).
abstract final class DashboardWire {
  static const channelName = 'zuraffa_dashboard';

  static Map<String, List<Object?>> decodeLayouts(Object? payload) {
    final raw = payload as Map<Object?, Object?>? ?? const {};
    return raw.map(
      (key, value) => MapEntry(
        key! as String,
        (value as List<Object?>? ?? const []).toList(),
      ),
    );
  }

  static List<Object?> encodeTiles(List<Object?> tiles) => tiles;
}
