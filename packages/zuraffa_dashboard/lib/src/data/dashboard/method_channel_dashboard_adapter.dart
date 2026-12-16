import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

import '../../domain/dashboard_port.dart';
import '../../domain/entities/dashboard_tile/dashboard_tile.dart';
import '../../domain/result_x.dart';

/// Bridges the [ZuraffaDashboardPlatform] native implementation onto the
/// pure-Dart [DashboardPort], so hosts compose the real platform stack with
/// the same constructor-injection seam as the in-memory tests:
///
/// ```dart
/// final module = DashboardModule(port: MethodChannelDashboardAdapter());
/// ```
///
/// Unknown wire tiles degrade away (skipped) instead of crashing the host
/// — forward-compatible against a newer native SDK writing richer shapes.
class MethodChannelDashboardAdapter implements DashboardPort {
  /// Creates the adapter over [platform] (defaults to
  /// [ZuraffaDashboardPlatform.instance]).
  MethodChannelDashboardAdapter({ZuraffaDashboardPlatform? platform})
    : platform = platform ?? ZuraffaDashboardPlatform.instance;

  /// The platform instance backing this adapter.
  final ZuraffaDashboardPlatform platform;

  @override
  Future<Result<Map<String, List<DashboardTile>>, AppFailure>> loadLayouts(
    ZfaContext context,
  ) async {
    final wire = await platform.loadLayouts(context);
    return wire.map(
      (layouts) =>
          layouts.map((id, tiles) => MapEntry(id, _decodeTiles(tiles))),
    );
  }

  @override
  Future<Result<void, AppFailure>> saveLayout(
    String dashboardId,
    List<DashboardTile> tiles,
    ZfaContext context,
  ) => platform.saveLayout(
    dashboardId,
    tiles.map((tile) => tile.toJson()).toList(),
    context,
  );

  @override
  Future<Result<void, AppFailure>> removeLayout(
    String dashboardId,
    ZfaContext context,
  ) => platform.removeLayout(dashboardId, context);

  @override
  Future<Result<void, AppFailure>> removeAll(ZfaContext context) =>
      platform.removeAll(context);

  /// Releases the underlying platform port.
  @override
  Future<void> dispose() => platform.dispose();

  /// Decodes wire tile maps; entries that fail to decode are skipped.
  static List<DashboardTile> _decodeTiles(List<Object?> tiles) {
    final decoded = <DashboardTile>[];
    for (final tile in tiles) {
      if (tile is! Map) continue;
      try {
        decoded.add(DashboardTile.fromJson(_deepStringKeys(tile)).orThrow);
      } on Object {
        // Unknown shape from a newer native SDK — degrade, never crash.
      }
    }
    return decoded;
  }

  /// The platform codec decodes maps with `Object?` keys while the
  /// generated `fromJson` casts to `Map<String, dynamic>` — convert
  /// recursively before decoding.
  static Map<String, Object?> _deepStringKeys(Map<Object?, Object?> map) => {
    for (final entry in map.entries)
      entry.key! as String: _deepValue(entry.value),
  };

  static Object? _deepValue(Object? value) {
    if (value is Map<Object?, Object?>) return _deepStringKeys(value);
    if (value is List<Object?>) return [for (final v in value) _deepValue(v)];
    return value;
  }
}
