import 'package:zuraffa_core/zuraffa_core.dart';

import '../../entities/dashboard/dashboard.dart';
import '../../errors/dashboard_errors.dart';
import '../../intents/dashboard_intents.dart';
import '../../repositories/dashboard_repository.dart';
import '../../result_x.dart';

/// Dashboard lifecycle (FR-003): creates a new, empty, non-default board
/// and persists it through the repository. Duplicate ids and empty
/// required fields fail typed.
final class CreateDashboardUseCase
    extends ZfaUseCase<CreateDashboardIntent, Dashboard> {
  CreateDashboardUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Dashboard> execute(
    CreateDashboardIntent intent,
    ZfaContext ctx,
  ) async {
    if (intent.id.isEmpty) {
      throw ArgumentError.value(intent.id, 'id', 'must not be empty');
    }
    if (intent.title.isEmpty) {
      throw ArgumentError.value(intent.title, 'title', 'must not be empty');
    }
    if (intent.owner.isEmpty) {
      throw ArgumentError.value(intent.owner, 'owner', 'must not be empty');
    }

    final existing = await _repository.get(intent.id, ctx);
    ctx.throwIfCancelled();
    switch (existing) {
      case Ok(:final value):
        throw DashboardFailures.duplicateDashboard(value.id);
      case Err(:final failure):
        // expected: the id is free; any other failure is real.
        if (failure.code != DashboardFailureCodes.dashboardNotFound) {
          throw failure;
        }
    }
    return (await _repository.create(
      Dashboard.fromTrusted(
        id: intent.id,
        title: intent.title,
        owner: intent.owner,
        tiles: const [],
        isDefault: false,
      ),
      ctx,
    )).orThrow;
  }
}
