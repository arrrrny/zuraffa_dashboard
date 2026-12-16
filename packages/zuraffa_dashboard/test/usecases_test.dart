import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';

const kMain = 'main';
const kOwner = 'user-1';
const kTile = 'tile.sales';

ZfaContext ctx() => ZfaContext.root();

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => fail('expected Ok, got Err($failure)'),
};

AppFailure failureOf<T>(Result<T, AppFailure> result) => switch (result) {
  Err<T, AppFailure>(:final failure) => failure,
  Ok<T, AppFailure>(:final value) => fail('expected Err, got Ok($value)'),
};

/// Shared repository wired over a fresh in-memory store per call.
DashboardRepository repositoryForTest() => DataDashboardRepository(
  InMemoryDashboardDataSource(InMemoryDashboardStore()),
);

DashboardTile sampleTile({int row = 0, int column = 0}) =>
    DashboardTile.fromTrusted(
      id: kTile,
      type: 'chart.sales',
      title: 'Sales',
      placement: TilePlacement.fromTrusted(
        row: row,
        column: column,
        rowSpan: 1,
        colSpan: 1,
      ),
      enabled: true,
      config: const {},
    );

/// Feature `001-v6-dashboard-migration` — the nine dashboard use cases
/// (FR-003), exercised against the in-memory store.
void main() {
  group('create dashboard (FR-003)', () {
    test(
      'creates and persists; duplicate id fails typed; empty fields rejected',
      () async {
        final repository = repositoryForTest();
        final useCase = CreateDashboardUseCase(repository);
        final c = ctx();

        final board = valueOf(
          await useCase.call(
            CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner),
            c,
          ),
        );
        expect(board.id, kMain, reason: 'the created board is returned');
        expect(
          board.isDefault,
          isFalse,
          reason: 'created boards are not defaults',
        );

        final listed = valueOf(await repository.getList(kOwner, c));
        expect(listed, hasLength(1), reason: 'the board is persisted');

        final duplicate = failureOf(
          await useCase.call(
            CreateDashboardIntent(id: kMain, title: 'Other', owner: kOwner),
            c,
          ),
        );
        expect(
          duplicate.code,
          DashboardFailureCodes.duplicateDashboard,
          reason: 'a duplicate dashboard id fails typed',
        );

        await expectLater(
          useCase.call(
            CreateDashboardIntent(id: '', title: 'X', owner: kOwner),
            c,
          ),
          throwsArgumentError,
          reason: 'an empty id is rejected',
        );
        await expectLater(
          useCase.call(
            CreateDashboardIntent(id: 'x', title: '', owner: kOwner),
            c,
          ),
          throwsArgumentError,
          reason: 'an empty title is rejected',
        );
        await expectLater(
          useCase.call(
            CreateDashboardIntent(id: 'x', title: 'X', owner: ''),
            c,
          ),
          throwsArgumentError,
          reason: 'an empty owner is rejected',
        );
      },
    );
  });

  group('list dashboards (FR-003)', () {
    test(
      'lists the owner dashboards; an unknown owner yields an empty list',
      () async {
        final repository = repositoryForTest();
        final c = ctx();
        final create = CreateDashboardUseCase(repository);
        await create.call(
          CreateDashboardIntent(id: 'a', title: 'A', owner: kOwner),
          c,
        );
        await create.call(
          CreateDashboardIntent(id: 'b', title: 'B', owner: 'user-2'),
          c,
        );
        final useCase = ListDashboardsUseCase(repository);

        final mine = valueOf(
          await useCase.call(ListDashboardsIntent(owner: kOwner), c),
        );
        expect(mine, hasLength(1), reason: 'only the owner boards return');
        expect(mine.first.id, 'a', reason: 'the matching board is returned');

        final theirs = valueOf(
          await useCase.call(ListDashboardsIntent(owner: 'nobody'), c),
        );
        expect(theirs, isEmpty, reason: 'unknown owner yields an empty list');
      },
    );
  });

  group('get dashboard (FR-003)', () {
    test(
      'returns the stored board; an unknown id answers the typed error',
      () async {
        final repository = repositoryForTest();
        final c = ctx();
        valueOf(
          await repository.create(
            Dashboard.fromTrusted(
              id: kMain,
              title: 'Main',
              owner: kOwner,
              tiles: const [],
              isDefault: false,
            ),
            c,
          ),
        );
        final useCase = GetDashboardUseCase(repository);

        final board = valueOf(
          await useCase.call(GetDashboardIntent(id: kMain), c),
        );
        expect(board.id, kMain, reason: 'the stored board is returned');

        final missing = failureOf(
          await useCase.call(GetDashboardIntent(id: 'missing'), c),
        );
        expect(
          missing.code,
          DashboardFailureCodes.dashboardNotFound,
          reason: 'an unknown id answers the typed not-found failure',
        );
      },
    );
  });

  group('add tile (FR-003)', () {
    test(
      'appends the tile and persists; duplicate tile id fails typed',
      () async {
        final repository = repositoryForTest();
        final c = ctx();
        await CreateDashboardUseCase(repository).call(
          CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner),
          c,
        );
        final useCase = AddTileUseCase(repository);
        final tile = sampleTile();

        final board = valueOf(
          await useCase.call(
            AddTileIntent(dashboardId: kMain, tile: tile.toJson()),
            c,
          ),
        );
        expect(board.tiles, hasLength(1), reason: 'the tile is appended');

        final stored = valueOf(await repository.get(kMain, c));
        expect(stored.tiles, hasLength(1), reason: 'the mutation persists');

        final duplicate = failureOf(
          await useCase.call(
            AddTileIntent(dashboardId: kMain, tile: tile.toJson()),
            c,
          ),
        );
        expect(
          duplicate.code,
          DashboardFailureCodes.duplicateTile,
          reason: 'a duplicate tile id fails typed',
        );

        final missingBoard = failureOf(
          await useCase.call(
            AddTileIntent(dashboardId: 'missing', tile: tile.toJson()),
            c,
          ),
        );
        expect(
          missingBoard.code,
          DashboardFailureCodes.dashboardNotFound,
          reason: 'an unknown dashboard answers the typed error',
        );
      },
    );
  });

  group('remove tile (FR-003)', () {
    test(
      'removes the tile; an unknown tile id answers the typed error',
      () async {
        final repository = repositoryForTest();
        final c = ctx();
        await CreateDashboardUseCase(repository).call(
          CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner),
          c,
        );
        final tile = sampleTile();
        await AddTileUseCase(repository)
            .call(AddTileIntent(dashboardId: kMain, tile: tile.toJson()), c);
        final useCase = RemoveTileUseCase(repository);

        final board = valueOf(
          await useCase.call(
            RemoveTileIntent(dashboardId: kMain, tileId: kTile),
            c,
          ),
        );
        expect(board.tiles, isEmpty, reason: 'the tile is removed');

        final missing = failureOf(
          await useCase.call(
            RemoveTileIntent(dashboardId: kMain, tileId: kTile),
            c,
          ),
        );
        expect(
          missing.code,
          DashboardFailureCodes.tileNotFound,
          reason: 'removing an absent tile answers the typed error',
        );
      },
    );
  });

  group('move tile (FR-003)', () {
    test(
      'updates row and column; an unknown tile answers the typed error',
      () async {
        final repository = repositoryForTest();
        final c = ctx();
        await CreateDashboardUseCase(repository).call(
          CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner),
          c,
        );
        await AddTileUseCase(repository).call(
          AddTileIntent(dashboardId: kMain, tile: sampleTile().toJson()),
          c,
        );
        final useCase = MoveTileUseCase(repository);

        final board = valueOf(
          await useCase.call(
            MoveTileIntent(
              dashboardId: kMain,
              tileId: kTile,
              row: 2,
              column: 3,
            ),
            c,
          ),
        );
        expect(board.tiles.first.placement.row, 2, reason: 'row updated');
        expect(board.tiles.first.placement.column, 3, reason: 'column updated');
        expect(
          board.tiles.first.placement.rowSpan,
          1,
          reason: 'spans unchanged by a move',
        );

        final missing = failureOf(
          await useCase.call(
            MoveTileIntent(
              dashboardId: kMain,
              tileId: 'missing',
              row: 1,
              column: 1,
            ),
            c,
          ),
        );
        expect(
          missing.code,
          DashboardFailureCodes.tileNotFound,
          reason: 'an unknown tile answers the typed error',
        );
      },
    );
  });

  group('resize tile (FR-003)', () {
    test(
      'updates spans with boundary enforcement; unknown tile typed error',
      () async {
        final repository = repositoryForTest();
        final c = ctx();
        await CreateDashboardUseCase(repository).call(
          CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner),
          c,
        );
        await AddTileUseCase(repository).call(
          AddTileIntent(
            dashboardId: kMain,
            tile: sampleTile(row: 1, column: 1).toJson(),
          ),
          c,
        );
        final useCase = ResizeTileUseCase(repository);

        final board = valueOf(
          await useCase.call(
            ResizeTileIntent(
              dashboardId: kMain,
              tileId: kTile,
              rowSpan: 2,
              colSpan: 3,
            ),
            c,
          ),
        );
        expect(
          board.tiles.first.placement.rowSpan,
          2,
          reason: 'rowSpan updated',
        );
        expect(
          board.tiles.first.placement.colSpan,
          3,
          reason: 'colSpan updated',
        );
        expect(board.tiles.first.placement.row, 1, reason: 'row unchanged');

        await expectLater(
          useCase.call(
            ResizeTileIntent(
              dashboardId: kMain,
              tileId: kTile,
              rowSpan: 0,
              colSpan: 1,
            ),
            c,
          ),
          throwsArgumentError,
          reason: 'rowSpan 0 is below the minimum 1',
        );

        final missing = failureOf(
          await useCase.call(
            ResizeTileIntent(
              dashboardId: kMain,
              tileId: 'missing',
              rowSpan: 1,
              colSpan: 1,
            ),
            c,
          ),
        );
        expect(
          missing.code,
          DashboardFailureCodes.tileNotFound,
          reason: 'an unknown tile answers the typed error',
        );
      },
    );
  });

  group('save dashboard (FR-003)', () {
    test('persists the board through the repository and the port', () async {
      final repository = repositoryForTest();
      final port = InMemoryDashboardAdapter();
      final c = ctx();
      await CreateDashboardUseCase(
        repository,
      ).call(CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner), c);
      await AddTileUseCase(
        repository,
      ).call(AddTileIntent(dashboardId: kMain, tile: sampleTile().toJson()), c);
      final useCase = SaveDashboardUseCase(repository, port);
      final board = valueOf(await repository.get(kMain, c));

      valueOf(
        await useCase.call(SaveDashboardIntent(dashboard: board.toJson()), c),
      );

      final stored = valueOf(await repository.get(kMain, c));
      expect(stored.tiles, hasLength(1), reason: 'repository holds the board');

      final layouts = valueOf(await port.loadLayouts(c));
      expect(layouts[kMain], hasLength(1), reason: 'port holds the layout');
      expect(layouts[kMain]!.first.id, kTile, reason: 'layout tile intact');
    });

    test('persists the passed board, not the stored one', () async {
      final repository = repositoryForTest();
      final port = InMemoryDashboardAdapter();
      final c = ctx();
      await CreateDashboardUseCase(
        repository,
      ).call(CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner), c);
      final board = valueOf(await repository.get(kMain, c));
      final edited = board.copyWith(title: 'Renamed');

      valueOf(
        await SaveDashboardUseCase(
          repository,
          port,
        ).call(SaveDashboardIntent(dashboard: edited.toJson()), c),
      );

      final stored = valueOf(await repository.get(kMain, c));
      expect(
        stored.title,
        'Renamed',
        reason: 'a caller mutation is persisted, not silently dropped',
      );
    });
  });

  group('reset dashboard (FR-003)', () {
    test(
      'restores the default template tiles; without a template clears',
      () async {
        final repository = repositoryForTest();
        final port = InMemoryDashboardAdapter();
        final c = ctx();

        // The owner's default template carries one canonical tile.
        valueOf(
          await repository.create(
            Dashboard.fromTrusted(
              id: 'template',
              title: 'Template',
              owner: kOwner,
              tiles: [
                DashboardTile.fromTrusted(
                  id: 'tile.default',
                  type: 'chart.revenue',
                  title: 'Revenue',
                  placement: const TilePlacement.fromTrusted(
                    row: 0,
                    column: 0,
                    rowSpan: 1,
                    colSpan: 2,
                  ),
                  enabled: true,
                  config: const {},
                ),
              ],
              isDefault: true,
            ),
            c,
          ),
        );

        await CreateDashboardUseCase(repository).call(
          CreateDashboardIntent(id: kMain, title: 'Main', owner: kOwner),
          c,
        );
        await AddTileUseCase(repository).call(
          AddTileIntent(
            dashboardId: kMain,
            tile: sampleTile(row: 3, column: 3).toJson(),
          ),
          c,
        );
        final useCase = ResetDashboardUseCase(repository, port);

        final reset = valueOf(
          await useCase.call(ResetDashboardIntent(dashboardId: kMain), c),
        );
        expect(reset.tiles, hasLength(1), reason: 'template tiles restored');
        expect(
          reset.tiles.first.id,
          'tile.default',
          reason: 'the canonical tile is restored',
        );
        expect(reset.id, kMain, reason: 'the board keeps its identity');

        final layouts = valueOf(await port.loadLayouts(c));
        expect(
          layouts[kMain]!.first.id,
          'tile.default',
          reason: 'the port layout mirrors the reset (stale custom tile gone)',
        );

        // A board whose owner has NO template resets to empty tiles.
        await CreateDashboardUseCase(repository).call(
          CreateDashboardIntent(id: 'solo', title: 'Solo', owner: 'user-2'),
          c,
        );
        final bare = valueOf(
          await useCase.call(ResetDashboardIntent(dashboardId: 'solo'), c),
        );
        expect(bare.tiles, isEmpty, reason: 'no template -> empty board');
      },
    );
  });
}
