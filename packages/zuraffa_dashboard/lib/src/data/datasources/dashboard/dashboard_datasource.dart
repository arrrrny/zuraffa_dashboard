import 'package:zuraffa_core/zuraffa_core.dart';

import '../../../domain/entities/dashboard/dashboard.dart';

/// The dashboard datasource contract (FR-002), mirroring the sibling
/// generated datasources: get one, list many, create, update.
///
/// Every method takes the caller's [ZfaContext] last and answers a
/// [Result] carrying a typed [AppFailure].
abstract interface class DashboardDataSource {
  /// Loads the board stored under [id].
  Future<Result<Dashboard, AppFailure>> get(String id, ZfaContext context);

  /// Lists the boards of [owner] (every board when [owner] is null/empty).
  Future<Result<List<Dashboard>, AppFailure>> getList(
    String? owner,
    ZfaContext context,
  );

  /// Stores [dashboard] as a new board.
  Future<Result<Dashboard, AppFailure>> create(
    Dashboard dashboard,
    ZfaContext context,
  );

  /// Stores the mutated [dashboard].
  Future<Result<Dashboard, AppFailure>> update(
    Dashboard dashboard,
    ZfaContext context,
  );
}
