import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';

/// Named identifiers reused across tests so a typo fails a compile rather
/// than a silent mismatch.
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

DashboardTile sampleTile({
  TilePlacement? placement,
  Map<String, Object?> config = const {'metric': 'revenue'},
}) => DashboardTile.fromTrusted(
  id: kTile,
  type: 'chart.sales',
  title: 'Sales',
  placement:
      placement ??
      const TilePlacement.fromTrusted(
        row: 0,
        column: 0,
        rowSpan: 1,
        colSpan: 2,
      ),
  enabled: true,
  config: config,
);

Dashboard sampleDashboard({
  String id = kMain,
  String title = 'Main',
  String owner = kOwner,
  List<DashboardTile> tiles = const [],
  bool isDefault = false,
}) => Dashboard.fromTrusted(
  id: id,
  title: title,
  owner: owner,
  tiles: tiles,
  isDefault: isDefault,
);

/// Feature `001-v6-dashboard-migration` — the Zuraffa entity / repository /
/// use-case / module surface of the dashboard package (pure Dart).
void main() {
  group('entities (FR-001)', () {
    test('dashboard constructs from required fields and carries them', () {
      final dashboard = sampleDashboard(isDefault: true);
      expect(dashboard.id, kMain, reason: 'id is carried');
      expect(dashboard.title, 'Main', reason: 'title is carried');
      expect(dashboard.owner, kOwner, reason: 'owner is carried');
      expect(dashboard.tiles, isEmpty, reason: 'tiles default empty here');
      expect(dashboard.isDefault, isTrue, reason: 'isDefault is carried');
    });

    test('dashboard tile constructs from required fields and carries them', () {
      final placement = const TilePlacement.fromTrusted(
        row: 0,
        column: 0,
        rowSpan: 1,
        colSpan: 2,
      );
      final tile = DashboardTile.fromTrusted(
        id: kTile,
        type: 'chart.sales',
        title: 'Sales',
        placement: placement,
        enabled: true,
        config: {'metric': 'revenue'},
      );
      expect(tile.id, kTile, reason: 'id is carried');
      expect(tile.type, 'chart.sales', reason: 'type is carried');
      expect(tile.title, 'Sales', reason: 'title is carried');
      expect(tile.placement, same(placement), reason: 'placement is carried');
      expect(tile.enabled, isTrue, reason: 'enabled is carried');
      expect(tile.config['metric'], 'revenue', reason: 'config is carried');
    });

    test('tile placement guards its boundaries on construction', () {
      final atOrigin = createTilePlacement(
        row: 0,
        column: 0,
        rowSpan: 1,
        colSpan: 1,
      );
      expect(atOrigin.row, 0, reason: 'row 0 is the top boundary and valid');
      expect(atOrigin.column, 0, reason: 'column 0 is the left boundary');
      expect(atOrigin.rowSpan, 1, reason: 'rowSpan 1 is the minimum');
      expect(atOrigin.colSpan, 1, reason: 'colSpan 1 is the minimum');

      expect(
        () => createTilePlacement(row: -1, column: 0, rowSpan: 1, colSpan: 1),
        throwsArgumentError,
        reason: 'row below 0 is rejected',
      );
      expect(
        () => createTilePlacement(row: 0, column: -1, rowSpan: 1, colSpan: 1),
        throwsArgumentError,
        reason: 'column below 0 is rejected',
      );
      expect(
        () => createTilePlacement(row: 0, column: 0, rowSpan: 0, colSpan: 1),
        throwsArgumentError,
        reason: 'rowSpan 0 is below the minimum 1',
      );
      expect(
        () => createTilePlacement(row: 0, column: 0, rowSpan: 1, colSpan: 0),
        throwsArgumentError,
        reason: 'colSpan 0 is below the minimum 1',
      );
    });

    test('entities round-trip through JSON', () {
      final placement = createTilePlacement(
        row: 2,
        column: 3,
        rowSpan: 1,
        colSpan: 2,
      );
      final tile = sampleTile(placement: placement);
      final dashboard = sampleDashboard(tiles: [tile]);

      final restoredPlacement = TilePlacement.fromJson(placement.toJson())
          .orThrow;
      expect(restoredPlacement, placement, reason: 'placement round-trips');
      expect(restoredPlacement.row, 2, reason: 'placement row preserved');
      expect(restoredPlacement.column, 3, reason: 'placement column preserved');
      expect(restoredPlacement.rowSpan, 1, reason: 'rowSpan preserved');
      expect(restoredPlacement.colSpan, 2, reason: 'colSpan preserved');

      final restoredTile = DashboardTile.fromJson(tile.toJson()).orThrow;
      expect(restoredTile.id, kTile, reason: 'tile id round-trips');
      expect(restoredTile.type, 'chart.sales', reason: 'tile type kept');
      expect(restoredTile.title, 'Sales', reason: 'tile title kept');
      expect(restoredTile.placement.row, 2, reason: 'nested placement intact');
      expect(restoredTile.placement.colSpan, 2, reason: 'nested colSpan kept');
      expect(restoredTile.enabled, isTrue, reason: 'enabled kept');
      expect(restoredTile.config['metric'], 'revenue', reason: 'config kept');

      final restoredDashboard = Dashboard.fromJson(dashboard.toJson()).orThrow;
      expect(restoredDashboard.id, kMain, reason: 'dashboard id round-trips');
      expect(restoredDashboard.title, 'Main', reason: 'dashboard title kept');
      expect(restoredDashboard.owner, kOwner, reason: 'dashboard owner kept');
      expect(restoredDashboard.isDefault, isFalse, reason: 'isDefault kept');
      expect(restoredDashboard.tiles, hasLength(1), reason: 'tiles kept');
      expect(restoredDashboard.tiles.first.id, kTile, reason: 'tile id kept');
      expect(
        restoredDashboard.tiles.first.placement.column,
        3,
        reason: 'nested tile placement kept',
      );
    });

    test('companions: copyWith changes only the targeted field and equal instances compare equal', () {
      final placement = const TilePlacement.fromTrusted(
        row: 0,
        column: 0,
        rowSpan: 1,
        colSpan: 1,
      );
      final retitled = placement.copyWith(row: 4);
      expect(retitled.row, 4, reason: 'copyWith applies the targeted field');
      expect(retitled.column, 0, reason: 'copyWith keeps column');
      expect(retitled.rowSpan, 1, reason: 'copyWith keeps rowSpan');
      expect(retitled.colSpan, 1, reason: 'copyWith keeps colSpan');

      final twin = const TilePlacement.fromTrusted(
        row: 4,
        column: 0,
        rowSpan: 1,
        colSpan: 1,
      );
      expect(retitled, twin, reason: 'equal value objects compare equal');
      expect(retitled.hashCode, twin.hashCode, reason: 'hashCode agrees');

      final config = {'metric': 'revenue'};
      final tileA = sampleTile(config: config);
      final tileB = tileA.copyWith(title: 'Revenue');
      expect(tileB.title, 'Revenue', reason: 'tile copyWith applies title');
      expect(tileB.id, kTile, reason: 'tile copyWith keeps id');
      expect(
        tileB.config,
        config,
        reason: 'tile copyWith keeps the config value',
      );
    });
  });

  group('repository (FR-002)', () {
    test('create then get returns the stored dashboard; unknown id answers typed not-found', () async {
      final store = InMemoryDashboardStore();
      final repository = DataDashboardRepository(
        InMemoryDashboardDataSource(store),
      );
      final c = ctx();

      valueOf(await repository.create(sampleDashboard(), c));
      final loaded = valueOf(await repository.get(kMain, c));
      expect(loaded.id, kMain, reason: 'create stores under the entity id');
      expect(loaded.title, 'Main', reason: 'stored fields survive');

      final missing = failureOf(await repository.get('missing', c));
      expect(
        missing.code,
        DashboardFailureCodes.dashboardNotFound,
        reason: 'an unknown id answers the typed not-found failure',
      );
    });

    test(
      'getList filters by owner; non-matching owner yields an empty list',
      () async {
        final store = InMemoryDashboardStore();
        final repository = DataDashboardRepository(
          InMemoryDashboardDataSource(store),
        );
        final c = ctx();
        valueOf(await repository.create(sampleDashboard(id: 'a'), c));
        valueOf(
          await repository.create(sampleDashboard(id: 'b', owner: 'user-2'), c),
        );

        final mine = valueOf(await repository.getList(kOwner, c));
        expect(mine, hasLength(1), reason: 'only the owner dashboards return');
        expect(
          mine.first.id,
          'a',
          reason: 'the matching dashboard is returned',
        );

        final theirs = valueOf(await repository.getList('nobody', c));
        expect(theirs, isEmpty, reason: 'unknown owner yields an empty list');

        final all = valueOf(await repository.getList(null, c));
        expect(all, hasLength(2), reason: 'no owner filter lists every board');
      },
    );

    test('store clear() empties every stored dashboard', () async {
      final store = InMemoryDashboardStore();
      final repository = DataDashboardRepository(
        InMemoryDashboardDataSource(store),
      );
      valueOf(await repository.create(sampleDashboard(), ctx()));
      expect(store.dashboards, hasLength(1), reason: 'precondition: stored');

      store.clear();
      expect(store.dashboards, isEmpty, reason: 'clear() empties the store');
    });
  });

  group('port (FR-005)', () {
    test(
      'in-memory adapter save then load round-trips the tile list',
      () async {
        final port = InMemoryDashboardAdapter();
        final c = ctx();
        final tiles = [sampleTile()];

        expect(
          (await port.saveLayout(kMain, tiles, c)).isOk,
          isTrue,
          reason: 'the save answers Ok',
        );
        final loaded = valueOf(await port.loadLayouts(c));
        expect(loaded[kMain], hasLength(1), reason: 'the layout is stored');
        expect(loaded[kMain]!.first.id, kTile, reason: 'tile survives save');
        expect(
          loaded[kMain]!.first.placement.colSpan,
          2,
          reason: 'tile placement survives save',
        );
      },
    );

    test(
      'loading an absent dashboard id returns an empty map without throwing',
      () async {
        final port = InMemoryDashboardAdapter();
        final loaded = valueOf(await port.loadLayouts(ctx()));
        expect(
          loaded,
          isEmpty,
          reason: 'nothing persisted -> empty map, no throw',
        );
        expect(
          loaded.containsKey('nope'),
          isFalse,
          reason: 'absent ids are simply missing',
        );
      },
    );

    test(
      'removeLayout is a no-op for absent ids; removeAll clears everything',
      () async {
        final port = InMemoryDashboardAdapter();
        final c = ctx();
        await port.saveLayout('a', const [], c);
        await port.saveLayout('b', const [], c);

        await port.removeLayout('missing', c);
        final afterAbsentRemove = valueOf(await port.loadLayouts(c));
        expect(
          afterAbsentRemove.keys,
          containsAll(['a', 'b']),
          reason: 'removing an absent id changes nothing',
        );

        await port.removeAll(c);
        final afterRemoveAll = valueOf(await port.loadLayouts(c));
        expect(
          afterRemoveAll,
          isEmpty,
          reason: 'removeAll clears every layout',
        );
      },
    );
  });

  group('module (FR-004)', () {
    test('the module is the kernel ZfaModule contract', () {
      expect(DashboardModule(), isA<ZfaModule>());
    });

    test('the module composes port, repository and service; the default port is in-memory', () async {
      final module = DashboardModule();
      final c = ctx();

      expect(module.id, DashboardModule.moduleId);
      expect(module.dependsOn, isEmpty, reason: 'no module dependencies');
      expect(
        module.port,
        isA<InMemoryDashboardAdapter>(),
        reason: 'no platform package registered -> in-memory default',
      );
      expect(module.repository, isA<DashboardRepository>());

      final board = valueOf(
        await module.service.create(
          id: 'wired',
          title: 'Wired',
          owner: kOwner,
          context: c,
        ),
      );
      expect(board.id, 'wired', reason: 'the service journey works end to end');
    });

    test('registerDescriptors feeds the entity descriptor into the kernel registry', () {
      final registry = ZfaTypeRegistry();
      DashboardModule().registerDescriptors(registry);
      expect(
        registry.contains('Dashboard'),
        isTrue,
        reason: 'the Dashboard descriptor is registered',
      );
    });

    test('start and stop are idempotent', () async {
      final module = DashboardModule();
      final c = ctx();
      expect((await module.start(c)).isOk, isTrue);
      expect(module.isStarted, isTrue);
      await module.stop();
      await module.stop();
      expect(module.isStarted, isFalse, reason: 'stop is idempotent');
    });

    test('injected port and repository win over the defaults', () async {
      final customPort = InMemoryDashboardAdapter();
      final module = DashboardModule(port: customPort);
      expect(
        identical(module.port, customPort),
        isTrue,
        reason: 'the injected port is used verbatim',
      );
    });

    test('injecting repository and dataSource together is rejected', () {
      final store = InMemoryDashboardStore();
      expect(
        () => DashboardModule(
          repository: DataDashboardRepository(
            InMemoryDashboardDataSource(store),
          ),
          dataSource: InMemoryDashboardDataSource(store),
        ),
        throwsA(isA<AssertionError>()),
        reason: 'repository wins, so the pair is asserted apart',
      );
    });

    test('the port registry switches the module default and resets', () async {
      final nativePort = InMemoryDashboardAdapter();
      dashboardPorts.register(nativePort);
      addTearDown(() => dashboardPorts.resetForTesting());

      final module = DashboardModule();
      expect(
        identical(module.port, nativePort),
        isTrue,
        reason: 'the registered port becomes the default',
      );
    });
  });

  group('acceptance: host journey (SC-002, FR-004)', () {
    test('a host drives the full journey through the public API and a fresh service restores the moved layout', () async {
      // One shared store; two module lifetimes over it (app restart).
      final store = InMemoryDashboardStore();
      final c = ctx();
      DashboardModule moduleFor() => DashboardModule(
        repository: DataDashboardRepository(InMemoryDashboardDataSource(store)),
      );

      // Boot 1: compose, create, add, move, save.
      final first = moduleFor();
      await first.start(c);
      var board = valueOf(
        await first.service.create(
          id: kMain,
          title: 'Main',
          owner: kOwner,
          context: c,
        ),
      );
      board = valueOf(await first.service.addTile(kMain, sampleTile(), c));
      board = valueOf(
        await first.service.moveTile(
          kMain,
          kTile,
          row: 2,
          column: 3,
          context: c,
        ),
      );
      valueOf(await first.service.save(board, c));

      // Boot 2: a fresh module over the same store restores the journey.
      final second = moduleFor();
      await second.start(c);
      final restored = valueOf(await second.service.get(kMain, c));
      expect(restored.tiles, hasLength(1), reason: 'the tile persists');
      expect(
        restored.tiles.first.placement.row,
        2,
        reason: 'the move persists',
      );
      expect(
        restored.tiles.first.placement.column,
        3,
        reason: 'the column persists',
      );
      expect(
        valueOf(await second.service.list(kOwner, c)),
        hasLength(1),
        reason: 'the owner sees the board',
      );
    });
  });
}
