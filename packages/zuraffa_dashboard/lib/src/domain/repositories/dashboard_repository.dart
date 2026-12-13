import 'package:zuraffa_core/zuraffa_core.dart';

import '../entities/dashboard/dashboard.dart';

/// Dashboard repository contract (FR-002) — the domain's view of
/// dashboard persistence, mirroring the sibling generated repositories.
///
/// Every method takes the caller's [ZfaContext] last and answers a
/// [Result] carrying a typed [AppFailure].
abstract interface class DashboardRepository {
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
