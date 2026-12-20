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
/// [Result]: a native channel error is mapped onto a typed [AppFailure]
/// by the channel driver, never rethrown raw.
///
/// This package is deliberately kernel-only (`zuraffa_core`): the Flutter
/// channel transport lives in the OS implementation packages, which supply
/// a [DashboardChannelInvoke] to [MethodChannelZuraffaDashboard]. The
/// interface itself never imports Flutter.
abstract class ZuraffaDashboardPlatform implements ZfaPlatformPort {
  /// Constructs a platform implementation, stamping it with the private
  /// token that makes the contract unimplementable from outside.
  ZuraffaDashboardPlatform() : _token = _platformToken;

  final Object _token;

  /// The one token every legitimate implementation carries.
  static final Object _platformToken = Object();

  /// The current implementation: the registry's cached port (the safe
  /// [DefaultZuraffaDashboardPlatform] until a platform package registers).
  static ZuraffaDashboardPlatform get instance =>
      zuraffaDashboardPlatforms.port;

  /// Platform packages register their native implementation here.
  static set instance(ZuraffaDashboardPlatform value) {
    verifyToken(value);
    zuraffaDashboardPlatforms.register(value);
  }

  /// Rejects [value] unless it was constructed by this interface.
  ///
  /// The token is a private field, so a class in another library cannot
  /// implement the contract at all; this check is the runtime half of the
  /// same guarantee (a subclass that somehow bypasses the constructor).
  static void verifyToken(ZuraffaDashboardPlatform value) {
    if (!identical(value._token, _platformToken)) {
      throw AssertionError(
        'Platform interfaces must extend ZuraffaDashboardPlatform, '
        'not implement it.',
      );
    }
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
zuraffaDashboardPlatforms = ZfaPlatformPortRegistry<ZuraffaDashboardPlatform>(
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

/// Maps native channel error codes onto the kernel's typed [AppFailure]
/// union without depending on Flutter.
///
/// The vendor code is preserved in the failure's `code` as
/// `platform.<vendorCode>` so a host can still branch on the native error
/// while the type stays a kernel variant.
abstract final class DashboardPlatformFailures {
  /// Normalizes a native [code] (and optional [message]).
  static AppFailure fromCode(String code, {String? message}) {
    final text = message ?? 'Native dashboard call failed ($code)';
    final failureCode = 'platform.$code';
    return switch (code) {
      'permission' || 'permission_denied' => AppFailure.policyDenied(
        message: text,
        code: failureCode,
      ),
      'unauthorized' || 'unauthenticated' => AppFailure.unauthenticated(
        message: text,
        code: failureCode,
      ),
      'storage' ||
      'storage_full' ||
      'disk_full' => AppFailure.storage(message: text, code: failureCode),
      'timeout' => AppFailure.timeout(message: text, code: failureCode),
      'unimplemented' => AppFailure.notFound(
        message: text,
        code: 'platform.unimplemented',
      ),
      _ => AppFailure.unexpected(message: text, code: failureCode),
    };
  }
}

/// A native channel error normalized without a Flutter dependency.
///
/// An OS implementation catches its platform's error type and rethrows this,
/// so the shared [MethodChannelZuraffaDashboard] driver keeps one taxonomy
/// for every platform.
final class DashboardChannelError implements Exception {
  /// Creates the error for a vendor [code] and optional [message].
  const DashboardChannelError(this.code, [this.message]);

  /// The native vendor code, e.g. `storage_full`.
  final String code;

  /// The native message, when the platform supplies one.
  final String? message;

  @override
  String toString() => 'DashboardChannelError($code): ${message ?? ''}';
}

/// The transport one OS implementation package supplies: invokes a method on
/// its native channel and normalizes platform errors into
/// [DashboardChannelError].
typedef DashboardChannelInvoke = Future<Object?> Function(
  String method, [
  Object? arguments,
]);

/// The platform contract over a caller-supplied channel transport.
///
/// The protocol semantics (wire decoding, failure taxonomy, context guard)
/// live here once; an OS package only supplies [DashboardChannelInvoke], so
/// this package stays free of Flutter.
class MethodChannelZuraffaDashboard extends ZuraffaDashboardPlatform {
  /// Creates the driver over [invoke].
  MethodChannelZuraffaDashboard({required this.invoke});

  /// The transport this driver speaks through.
  final DashboardChannelInvoke invoke;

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
    } on DashboardChannelError catch (error) {
      throw DashboardPlatformFailures.fromCode(
        error.code,
        message: error.message,
      );
    }
  }, context: context);

  @override
  Future<Result<Map<String, List<Object?>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) => _guard(() async {
    final raw = await invoke('loadLayouts');
    return DashboardWire.decodeLayouts(raw);
  }, context);

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<Object?> tiles,
    ZfaContext context,
  ) => _guard(() async {
    await invoke('saveLayout', [dashboardId, DashboardWire.encodeTiles(tiles)]);
  }, context);

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) => _guard(() async {
    await invoke('removeLayout', [dashboardId]);
  }, context);

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) =>
      _guard(() async {
        await invoke('removeAll');
      }, context);
}

/// Wire shape helpers shared by the channel driver and the port bridge.
///
/// Layouts travel as JSON maps of the persisted dashboard:
/// `{dashboardId: [tile, …]}` with tiles serialized through their
/// generated `toWire` (fields: id, type, title, placement, enabled,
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
