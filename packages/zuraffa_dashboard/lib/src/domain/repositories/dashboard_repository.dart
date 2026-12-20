import 'package:zuraffa_core/zuraffa_core.dart';

import '../entities/dashboard/dashboard.dart';
import '../entities/dashboard_tile/dashboard_tile.dart';

/// Dashboard repository contract (FR-002) — the domain's view of
/// dashboard persistence, mirroring the sibling generated repositories.
///
/// Every method takes the caller's [ZfaContext] last and answers a
/// [Result] carrying a typed [AppFailure].
abstract interface class DashboardRepository {
  /// Builds an empty, non-default board for [id], [title] and [owner].
  ///
  /// Entity construction is the data layer's boundary work (the generated
  /// `fromTrusted` constructor), so the domain asks for a board instead of
  /// constructing one itself.
  Future<Result<Dashboard, AppFailure>> newDashboard({
    required String id,
    required String title,
    required String owner,
    required ZfaContext context,
  });

  /// Decodes a persisted tile wire map at the data boundary.
  ///
  /// The generated `fromWire` codec is boundary machinery; keeping it behind
  /// the repository is what lets the domain work with the typed entity only.
  Future<Result<DashboardTile, AppFailure>> decodeTile(
    Map<String, Object?> wire,
    ZfaContext context,
  );

  /// Decodes a persisted dashboard wire map at the data boundary.
  Future<Result<Dashboard, AppFailure>> decodeDashboard(
    Map<String, Object?> wire,
    ZfaContext context,
  );

  /// Loads the board stored under [id].
  Future<Result<Dashboard, AppFailure>> get(String id, ZfaContext context);

  /// Lists the boards of [owner] (every board when [owner] is null/empty).
  Future<Result<List<Dashboard>, AppFailure>> getList(
    String? owner,
    ZfaContext context,
  );

  /// Persists a new [dashboard].
  Future<Result<Dashboard, AppFailure>> create(
    Dashboard dashboard,
    ZfaContext context,
  );

  /// Persists the mutated [dashboard] (tile add/remove/move/resize).
  Future<Result<Dashboard, AppFailure>> update(
    Dashboard dashboard,
    ZfaContext context,
  );
}
