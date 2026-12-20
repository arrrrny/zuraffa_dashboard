import 'package:zuraffa_core/zuraffa_core.dart';

import '../../../domain/entities/dashboard/dashboard.dart';
import '../../../domain/repositories/dashboard_repository.dart';

/// The dashboard datasource contract (FR-002): the domain repository
/// implemented at the data boundary. A concrete datasource is therefore a
/// concrete repository too, and lives where the proof chain requires it
/// (`data/datasources`, named `*DataSource`).
///
/// Every method takes the caller's [ZfaContext] last and answers a
/// [Result] carrying a typed [AppFailure].
abstract interface class DashboardDataSource implements DashboardRepository {
  /// Loads the board stored under [id].
  @override
  Future<Result<Dashboard, AppFailure>> get(String id, ZfaContext context);

  /// Lists the boards of [owner] (every board when [owner] is null/empty).
  @override
  Future<Result<List<Dashboard>, AppFailure>> getList(
    String? owner,
    ZfaContext context,
  );

  /// Stores [dashboard] as a new board.
  @override
  Future<Result<Dashboard, AppFailure>> create(
    Dashboard dashboard,
    ZfaContext context,
  );

  /// Stores the mutated [dashboard].
  @override
  Future<Result<Dashboard, AppFailure>> update(
    Dashboard dashboard,
    ZfaContext context,
  );
}
