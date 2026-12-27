import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';
import 'package:zuraffa_dashboard_android/zuraffa_dashboard_android.dart';
import 'package:zuraffa_dashboard_ios/zuraffa_dashboard_ios.dart';
import 'package:zuraffa_dashboard_macos/zuraffa_dashboard_macos.dart';
import 'package:zuraffa_dashboard_platform_interface/zuraffa_dashboard_platform_interface.dart';

const String _kOwner = 'example-owner';
const String _kBoardId = 'example-main';
const String _kTileId = 'tile.kpi';
const MethodChannel _kChannel = MethodChannel(DashboardWire.channelName);

T _expectOk<T>(Result<T, AppFailure> result) => switch (result) {
  Ok<T, AppFailure>(:final value) => value,
  Err<T, AppFailure>(:final failure) => fail(
    'Expected Ok, got Err(${failure.code}: ${failure.message})',
  ),
};

AppFailure _expectErr<T>(Result<T, AppFailure> result) => switch (result) {
  Err<T, AppFailure>(:final failure) => failure,
  Ok<T, AppFailure>(:final value) => fail('Expected Err, got Ok($value)'),
};

DashboardTile _sampleTile({
  String id = _kTileId,
  int row = 0,
  int column = 0,
  int rowSpan = 1,
  int colSpan = 2,
  Map<String, Object?> config = const {
    'value': '128',
    'nested': {
      'labels': ['A', 'B'],
      'counts': [10, 20],
    },
  },
}) => DashboardTile.fromTrusted(
  id: id,
  type: 'stat',
  title: 'KPI',
  placement: TilePlacement.fromTrusted(
    row: row,
    column: column,
    rowSpan: rowSpan,
    colSpan: colSpan,
  ),
  enabled: true,
  config: config,
);

Dashboard _sampleBoard({
  String id = _kBoardId,
  String title = 'Example Board',
  String owner = _kOwner,
  List<DashboardTile> tiles = const [],
  bool isDefault = false,
}) => Dashboard.fromTrusted(
  id: id,
  title: title,
  owner: owner,
  tiles: tiles,
  isDefault: isDefault,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final passedReqs = <String>{};

  void markPass(String reqId, String title) {
    passedReqs.add(reqId);
    // ignore: avoid_print
    print('[PASS] $reqId: $title');
  }

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_kChannel, null);
    await dashboardPorts.resetForTesting();
    await zuraffaDashboardPlatforms.resetForTesting();
  });

  tearDownAll(() {
    const expected = {
      'REQ-01',
      'REQ-02',
      'REQ-03',
      'REQ-04',
      'REQ-05',
      'REQ-06',
      'REQ-07',
      'REQ-08',
      'REQ-09',
      'REQ-10',
      'REQ-11',
      'REQ-12',
    };
    if (passedReqs.containsAll(expected)) {
      // ignore: avoid_print
      print('ALL CHECKS PASSED (${passedReqs.length}/${expected.length})');
    }
  });

  test('REQ-01: Core entities & Zorphy archetypes round-trip cleanly', () {
    final placement = TilePlacement.fromTrusted(
      row: 1,
      column: 2,
      rowSpan: 2,
      colSpan: 3,
    );
    final tile = _sampleTile(
      row: placement.row,
      column: placement.column,
      rowSpan: placement.rowSpan,
      colSpan: placement.colSpan,
    );
    final board = _sampleBoard(tiles: [tile], isDefault: true);

    final wire = board.toWire();
    final decoded = Dashboard.fromWire(wire).orThrow;
    expect(decoded, equals(board));
    expect(decoded.hashCode, equals(board.hashCode));
    expect(decoded.tiles.single.config['nested'], {
      'labels': ['A', 'B'],
      'counts': [10, 20],
    });
    expect(decoded.isDefault, isTrue);

    final renamed = board.copyWith(title: 'Renamed', isDefault: false);
    expect(renamed.title, 'Renamed');
    expect(renamed.isDefault, isFalse);
    expect(renamed.tiles, equals(board.tiles));

    final tileJson = tile.toJson();
    expect(DashboardTile.fromJson(tileJson).orThrow, equals(tile));

    final placementWire = placement.toWire();
    expect(TilePlacement.fromWire(placementWire).orThrow, equals(placement));

    final corrupt = Dashboard.fromWire({'id': 42, 'tiles': 'invalid'});
    expect(corrupt.isOk, isFalse);

    final corruptTile = DashboardTile.fromWire({'id': null});
    expect(corruptTile.isOk, isFalse);

    final corruptPlacement = TilePlacement.fromWire({'row': 'bad'});
    expect(corruptPlacement.isOk, isFalse);

    markPass('REQ-01', 'Core Entities & Zorphy Archetypes');
  });

  test('REQ-02: Board intents & wire codec tables round-trip cleanly', () {
    final board = _sampleBoard(tiles: [_sampleTile()]);

    final create = CreateDashboardIntent(
      id: _kBoardId,
      title: 'Main',
      owner: _kOwner,
    );
    final list = ListDashboardsIntent(owner: _kOwner);
    final get = GetDashboardIntent(id: _kBoardId);
    final save = SaveDashboardIntent(dashboard: board.toWire());
    final reset = ResetDashboardIntent(dashboardId: _kBoardId);

    final createType = CreateDashboardIntentWireCodecs.table.typeNameOf(create);
    expect(createType, isNotNull);
    final createEncoded = CreateDashboardIntentWireCodecs.table.encodeWire(
      create,
    );
    expect(
      CreateDashboardIntentWireCodecs.table.decodeWire(
        createType!,
        createEncoded!,
      ),
      create,
    );
    final listType = ListDashboardsIntentWireCodecs.table.typeNameOf(list);
    expect(listType, isNotNull);
    expect(
      ListDashboardsIntentWireCodecs.table.decodeWire(
        listType!,
        ListDashboardsIntentWireCodecs.table.encodeWire(list)!,
      ),
      list,
    );
    final getType = GetDashboardIntentWireCodecs.table.typeNameOf(get);
    expect(getType, isNotNull);
    expect(
      GetDashboardIntentWireCodecs.table.decodeWire(
        getType!,
        GetDashboardIntentWireCodecs.table.encodeWire(get)!,
      ),
      get,
    );
    final saveType = SaveDashboardIntentWireCodecs.table.typeNameOf(save);
    expect(saveType, isNotNull);
    final decodedSave = SaveDashboardIntentWireCodecs.table.decodeWire(
      saveType!,
      SaveDashboardIntentWireCodecs.table.encodeWire(save)!,
    );
    expect(decodedSave, isNotNull);
    expect(Dashboard.fromWire(decodedSave!.dashboard).orThrow, equals(board));
    final resetType = ResetDashboardIntentWireCodecs.table.typeNameOf(reset);
    expect(resetType, isNotNull);
    expect(
      ResetDashboardIntentWireCodecs.table.decodeWire(
        resetType!,
        ResetDashboardIntentWireCodecs.table.encodeWire(reset)!,
      ),
      reset,
    );

    expect(
      CreateDashboardIntentWireCodecs.table.decodeWire(
        CreateDashboardIntentWireCodecs.table.typeNames.first,
        {'id': 123},
      ),
      isNull,
    );
    expect(
      ListDashboardsIntentWireCodecs.table.decodeWire(
        ListDashboardsIntentWireCodecs.table.typeNames.first,
        {'owner': false},
      ),
      isNull,
    );
    expect(
      GetDashboardIntentWireCodecs.table.decodeWire(
        GetDashboardIntentWireCodecs.table.typeNames.first,
        {'id': null},
      ),
      isNull,
    );
    expect(
      SaveDashboardIntentWireCodecs.table.decodeWire(
        SaveDashboardIntentWireCodecs.table.typeNames.first,
        {'dashboard': 'bad'},
      ),
      isNull,
    );
    expect(
      ResetDashboardIntentWireCodecs.table.decodeWire(
        ResetDashboardIntentWireCodecs.table.typeNames.first,
        {'dashboardId': 99},
      ),
      isNull,
    );

    markPass('REQ-02', 'Board Intents & Wire Codecs');
  });

  test('REQ-03: Tile intents & wire codec tables round-trip cleanly', () {
    final tile = _sampleTile();

    final add = AddTileIntent(dashboardId: _kBoardId, tile: tile.toWire());
    final remove = RemoveTileIntent(dashboardId: _kBoardId, tileId: _kTileId);
    final move = MoveTileIntent(
      dashboardId: _kBoardId,
      tileId: _kTileId,
      row: 2,
      column: 3,
    );
    final resize = ResizeTileIntent(
      dashboardId: _kBoardId,
      tileId: _kTileId,
      rowSpan: 2,
      colSpan: 4,
    );

    final addType = AddTileIntentWireCodecs.table.typeNameOf(add);
    expect(addType, isNotNull);
    final decodedAdd = AddTileIntentWireCodecs.table.decodeWire(
      addType!,
      AddTileIntentWireCodecs.table.encodeWire(add)!,
    );
    expect(decodedAdd, equals(add));
    expect(DashboardTile.fromWire(decodedAdd!.tile).orThrow, equals(tile));

    final removeType = RemoveTileIntentWireCodecs.table.typeNameOf(remove);
    expect(removeType, isNotNull);
    expect(
      RemoveTileIntentWireCodecs.table.decodeWire(
        removeType!,
        RemoveTileIntentWireCodecs.table.encodeWire(remove)!,
      ),
      remove,
    );
    final moveType = MoveTileIntentWireCodecs.table.typeNameOf(move);
    expect(moveType, isNotNull);
    expect(
      MoveTileIntentWireCodecs.table.decodeWire(
        moveType!,
        MoveTileIntentWireCodecs.table.encodeWire(move)!,
      ),
      move,
    );
    final resizeType = ResizeTileIntentWireCodecs.table.typeNameOf(resize);
    expect(resizeType, isNotNull);
    expect(
      ResizeTileIntentWireCodecs.table.decodeWire(
        resizeType!,
        ResizeTileIntentWireCodecs.table.encodeWire(resize)!,
      ),
      resize,
    );

    expect(
      AddTileIntentWireCodecs.table.decodeWire(
        AddTileIntentWireCodecs.table.typeNames.first,
        {'tile': 'bad'},
      ),
      isNull,
    );
    expect(
      RemoveTileIntentWireCodecs.table.decodeWire(
        RemoveTileIntentWireCodecs.table.typeNames.first,
        {'tileId': 1},
      ),
      isNull,
    );
    expect(
      MoveTileIntentWireCodecs.table.decodeWire(
        MoveTileIntentWireCodecs.table.typeNames.first,
        {
          'dashboardId': _kBoardId,
          'tileId': _kTileId,
          'row': 'not-an-int',
          'column': 0,
        },
      ),
      isNull,
    );
    expect(
      ResizeTileIntentWireCodecs.table.decodeWire(
        ResizeTileIntentWireCodecs.table.typeNames.first,
        {
          'dashboardId': _kBoardId,
          'tileId': _kTileId,
          'rowSpan': 'bad',
          'colSpan': 1,
        },
      ),
      isNull,
    );

    markPass('REQ-03', 'Tile Intents & Wire Codecs');
  });

  test('REQ-04: Failure vocabulary & boundary unwrap helpers', () {
    expect(
      DashboardFailures.dashboardNotFound('d1').code,
      DashboardFailureCodes.dashboardNotFound,
    );
    expect(
      DashboardFailures.duplicateDashboard('d1').code,
      DashboardFailureCodes.duplicateDashboard,
    );
    expect(
      DashboardFailures.duplicateTile('d1', 't1').code,
      DashboardFailureCodes.duplicateTile,
    );
    expect(
      DashboardFailures.tileNotFound('d1', 't1').code,
      DashboardFailureCodes.tileNotFound,
    );

    final okResult = Result<int, AppFailure>.ok(7);
    expect(okResult.orThrow, 7);

    final errResult = Result<int, AppFailure>.err(
      DashboardFailures.dashboardNotFound('missing'),
    );
    expect(
      () => errResult.orThrow,
      throwsA(
        isA<AppFailure>().having(
          (f) => f.code,
          'code',
          DashboardFailureCodes.dashboardNotFound,
        ),
      ),
    );

    final validBoundary = Dashboard.fromWire(_sampleBoard().toWire());
    expect(validBoundary.orThrow.id, _kBoardId);

    final invalidBoundary = Dashboard.fromWire({'id': 123});
    expect(
      () => invalidBoundary.orThrow,
      throwsA(
        isA<BoundaryViolationFailure>().having(
          (f) => f.code,
          'code',
          'boundary.invalid_payload',
        ),
      ),
    );

    markPass('REQ-04', 'Failures & Boundary Unwrap');
  });

  test(
    'REQ-05: Port, repository, datasource, store & adapter parity',
    () async {
      final ctx = ZfaContext.root();
      final store = InMemoryDashboardStore();
      final DashboardRepository repo = InMemoryDashboardDataSource(store);
      final board = _sampleBoard(tiles: [_sampleTile()]);

      expect(_expectOk(await repo.create(board, ctx)), equals(board));
      expect(_expectOk(await repo.get(_kBoardId, ctx)), equals(board));
      expect(_expectOk(await repo.getList(_kOwner, ctx)), hasLength(1));
      store.clear();
      expect(_expectOk(await repo.getList(_kOwner, ctx)), isEmpty);

      final backing = <String, List<Object?>>{};
      var failChannel = false;
      final channelPlatform = MethodChannelZuraffaDashboard(
        invoke: (method, [arguments]) async {
          if (failChannel) {
            throw const DashboardChannelError('storage_full', 'disk full');
          }
          switch (method) {
            case 'loadLayouts':
              return Map<String, List<Object?>>.from(backing);
            case 'saveLayout':
              final args = arguments! as List<Object?>;
              backing[args[0]! as String] = args[1]! as List<Object?>;
              return null;
            case 'removeLayout':
              final args = arguments! as List<Object?>;
              backing.remove(args[0]! as String);
              return null;
            case 'removeAll':
              backing.clear();
              return null;
            default:
              throw DashboardChannelError('unimplemented', method);
          }
        },
      );

      final ports = <DashboardPort>[
        InMemoryDashboardAdapter(),
        MethodChannelDashboardAdapter(platform: channelPlatform),
      ];
      final tiles = [_sampleTile()];

      for (final port in ports) {
        expect(_expectOk(await port.loadLayouts(ctx)), isEmpty);
        _expectOk(await port.saveLayout(_kBoardId, tiles, ctx));
        final loaded = _expectOk(await port.loadLayouts(ctx));
        expect(loaded[_kBoardId], equals(tiles));
        expect(loaded[_kBoardId]!.single.config['nested'], {
          'labels': ['A', 'B'],
          'counts': [10, 20],
        });
        _expectOk(await port.removeLayout(_kBoardId, ctx));
        expect(_expectOk(await port.loadLayouts(ctx)), isEmpty);
        _expectOk(await port.saveLayout(_kBoardId, tiles, ctx));
        _expectOk(await port.removeAll(ctx));
        expect(_expectOk(await port.loadLayouts(ctx)), isEmpty);
      }

      failChannel = true;
      final channelPort = MethodChannelDashboardAdapter(
        platform: channelPlatform,
      );
      final failure = _expectErr(await channelPort.loadLayouts(ctx));
      expect(failure, isA<StorageFailure>());
      expect(failure.code, 'platform.storage_full');

      markPass('REQ-05', 'Port, Repository & Data Adapters');
    },
  );

  test('REQ-06: Board lifecycle use cases end-to-end', () async {
    final ctx = ZfaContext.root();
    final repo = InMemoryDashboardDataSource(InMemoryDashboardStore());
    final port = InMemoryDashboardAdapter();

    final create = CreateDashboardUseCase(repo);
    final list = ListDashboardsUseCase(repo);
    final get = GetDashboardUseCase(repo);
    final save = SaveDashboardUseCase(repo, port);
    final reset = ResetDashboardUseCase(repo, port);

    final template = _sampleBoard(
      id: 'template',
      title: 'Default Template',
      tiles: [_sampleTile(id: 'tile.template')],
      isDefault: true,
    );
    _expectOk(await repo.create(template, ctx));

    final created = _expectOk(
      await create.call(
        CreateDashboardIntent(id: _kBoardId, title: 'Main', owner: _kOwner),
        ctx,
      ),
    );
    expect(created.tiles, isEmpty);

    final listed = _expectOk(
      await list.call(ListDashboardsIntent(owner: _kOwner), ctx),
    );
    expect(listed.map((b) => b.id).toSet(), {'template', _kBoardId});

    final fetched = _expectOk(
      await get.call(GetDashboardIntent(id: _kBoardId), ctx),
    );
    expect(fetched.id, _kBoardId);

    final edited = fetched.copyWith(
      title: 'Edited',
      tiles: [_sampleTile(id: 'tile.custom')],
    );
    _expectOk(
      await save.call(SaveDashboardIntent(dashboard: edited.toWire()), ctx),
    );
    expect(_expectOk(await port.loadLayouts(ctx))[_kBoardId], hasLength(1));

    final restored = _expectOk(
      await reset.call(ResetDashboardIntent(dashboardId: _kBoardId), ctx),
    );
    expect(restored.tiles.map((t) => t.id).toList(), ['tile.template']);

    final missingGet = _expectErr(
      await get.call(GetDashboardIntent(id: 'nope'), ctx),
    );
    expect(missingGet.code, DashboardFailureCodes.dashboardNotFound);

    final missingReset = _expectErr(
      await reset.call(ResetDashboardIntent(dashboardId: 'nope'), ctx),
    );
    expect(missingReset.code, DashboardFailureCodes.dashboardNotFound);

    // Owner without a default template resets to empty.
    _expectOk(
      await create.call(
        CreateDashboardIntent(id: 'no-tpl', title: 'Solo', owner: 'solo-owner'),
        ctx,
      ),
    );
    final soloReset = _expectOk(
      await reset.call(ResetDashboardIntent(dashboardId: 'no-tpl'), ctx),
    );
    expect(soloReset.tiles, isEmpty);

    markPass('REQ-06', 'Board Lifecycle Use Cases');
  });

  test('REQ-07: Tile manipulation use cases & error paths', () async {
    final ctx = ZfaContext.root();
    final repo = InMemoryDashboardDataSource(InMemoryDashboardStore());
    _expectOk(
      await CreateDashboardUseCase(repo).call(
        CreateDashboardIntent(id: _kBoardId, title: 'Main', owner: _kOwner),
        ctx,
      ),
    );

    final add = AddTileUseCase(repo);
    final move = MoveTileUseCase(repo);
    final resize = ResizeTileUseCase(repo);
    final remove = RemoveTileUseCase(repo);

    final tile = _sampleTile(row: 0, column: 0, rowSpan: 1, colSpan: 2);
    final afterAdd = _expectOk(
      await add.call(
        AddTileIntent(dashboardId: _kBoardId, tile: tile.toWire()),
        ctx,
      ),
    );
    expect(afterAdd.tiles, hasLength(1));

    final dup = _expectErr(
      await add.call(
        AddTileIntent(dashboardId: _kBoardId, tile: tile.toWire()),
        ctx,
      ),
    );
    expect(dup.code, DashboardFailureCodes.duplicateTile);

    final afterMove = _expectOk(
      await move.call(
        MoveTileIntent(
          dashboardId: _kBoardId,
          tileId: _kTileId,
          row: 3,
          column: 2,
        ),
        ctx,
      ),
    );
    expect(afterMove.tiles.single.placement.row, 3);
    expect(afterMove.tiles.single.placement.column, 2);
    expect(afterMove.tiles.single.placement.rowSpan, 1);
    expect(afterMove.tiles.single.placement.colSpan, 2);

    final afterResize = _expectOk(
      await resize.call(
        ResizeTileIntent(
          dashboardId: _kBoardId,
          tileId: _kTileId,
          rowSpan: 2,
          colSpan: 4,
        ),
        ctx,
      ),
    );
    expect(afterResize.tiles.single.placement.row, 3);
    expect(afterResize.tiles.single.placement.column, 2);
    expect(afterResize.tiles.single.placement.rowSpan, 2);
    expect(afterResize.tiles.single.placement.colSpan, 4);

    final afterRemove = _expectOk(
      await remove.call(
        RemoveTileIntent(dashboardId: _kBoardId, tileId: _kTileId),
        ctx,
      ),
    );
    expect(afterRemove.tiles, isEmpty);

    final missingRemove = _expectErr(
      await remove.call(
        RemoveTileIntent(dashboardId: _kBoardId, tileId: _kTileId),
        ctx,
      ),
    );
    expect(missingRemove.code, DashboardFailureCodes.tileNotFound);

    final missingMove = _expectErr(
      await move.call(
        MoveTileIntent(
          dashboardId: _kBoardId,
          tileId: 'ghost',
          row: 0,
          column: 0,
        ),
        ctx,
      ),
    );
    expect(missingMove.code, DashboardFailureCodes.tileNotFound);

    markPass('REQ-07', 'Tile Manipulation Use Cases');
  });

  test(
    'REQ-08: DashboardModule, dashboardPorts & DashboardService facade',
    () async {
      final ctx = ZfaContext.root();

      // Default resolution falls back to InMemoryDashboardAdapter.
      final defaultModule = DashboardModule();
      expect(defaultModule.port, isA<InMemoryDashboardAdapter>());
      _expectOk(await defaultModule.start(ctx));
      expect(defaultModule.isStarted, isTrue);
      await defaultModule.stop();
      expect(defaultModule.isStarted, isFalse);

      // Registry override takes precedence and resets cleanly.
      final customPort = InMemoryDashboardAdapter();
      dashboardPorts.register(customPort);
      final registryModule = DashboardModule();
      expect(registryModule.port, same(customPort));
      await dashboardPorts.resetForTesting();
      expect(DashboardModule().port, isA<InMemoryDashboardAdapter>());

      // Constructor injection overrides registry defaults.
      final injectedPort = InMemoryDashboardAdapter();
      final injectedRepo = InMemoryDashboardDataSource(
        InMemoryDashboardStore(),
      );
      final injectedModule = DashboardModule(
        port: injectedPort,
        repository: injectedRepo,
      );
      expect(injectedModule.port, same(injectedPort));
      expect(injectedModule.repository, same(injectedRepo));

      // Cancelled context returns Err(CancelledFailure) via guard.
      final cancelledToken = CancellationToken()..cancel('user abort');
      final cancelledCtx = ZfaContext.root(cancellation: cancelledToken);
      expect(
        _expectErr(await injectedModule.start(cancelledCtx)),
        isA<CancelledFailure>(),
      );
      expect(
        _expectErr(await injectedModule.service.layouts(cancelledCtx)),
        isA<CancelledFailure>(),
      );

      // Full restart cycle works cleanly.
      _expectOk(await injectedModule.start(ctx));
      final board = _expectOk(
        await injectedModule.service.create(
          id: _kBoardId,
          title: 'Service Board',
          owner: _kOwner,
          context: ctx,
        ),
      );
      _expectOk(await injectedModule.service.save(board, ctx));
      expect(
        _expectOk(await injectedModule.service.layouts(ctx)).keys,
        contains(_kBoardId),
      );
      await injectedModule.stop();

      markPass('REQ-08', 'Module, Registry & Service Facade');
    },
  );

  test('REQ-09: Platform interface contract & default instance', () async {
    final ctx = ZfaContext.root();
    final defaults = DefaultZuraffaDashboardPlatform();
    expect(_expectOk(await defaults.loadLayouts(ctx)), isEmpty);
    _expectOk(await defaults.saveLayout(_kBoardId, const [], ctx));
    _expectOk(await defaults.removeLayout(_kBoardId, ctx));
    _expectOk(await defaults.removeAll(ctx));

    final probe = _FakePlatform();
    ZuraffaDashboardPlatform.verifyToken(probe);
    ZuraffaDashboardPlatform.instance = probe;
    expect(ZuraffaDashboardPlatform.instance, same(probe));
    await zuraffaDashboardPlatforms.resetForTesting();
    expect(
      ZuraffaDashboardPlatform.instance,
      isA<DefaultZuraffaDashboardPlatform>(),
    );

    const err = DashboardChannelError('timeout', 'took too long');
    expect(err.code, 'timeout');
    expect(err.message, 'took too long');
    expect(err.toString(), contains('timeout'));
    expect(
      DashboardPlatformFailures.fromCode(err.code, message: err.message),
      isA<TimeoutFailure>(),
    );

    markPass('REQ-09', 'Platform Contract & Default Instance');
  });

  test('REQ-10: MethodChannel client & wire format', () async {
    final ctx = ZfaContext.root();
    final rawTiles = [_sampleTile().toWire()];
    final encoded = DashboardWire.encodeTiles(rawTiles);
    final decoded = DashboardWire.decodeLayouts({_kBoardId: encoded});
    expect(decoded[_kBoardId], hasLength(1));

    var mode = 'ok';
    final client = MethodChannelZuraffaDashboard(
      invoke: (method, [arguments]) async {
        if (mode == 'error') {
          throw const DashboardChannelError('permission_denied', 'no access');
        }
        if (mode == 'bad-payload') {
          return 'not-a-map';
        }
        return method == 'loadLayouts' ? {_kBoardId: encoded} : null;
      },
    );

    expect(_expectOk(await client.loadLayouts(ctx))[_kBoardId], hasLength(1));
    _expectOk(await client.saveLayout(_kBoardId, rawTiles, ctx));
    _expectOk(await client.removeLayout(_kBoardId, ctx));
    _expectOk(await client.removeAll(ctx));

    mode = 'error';
    final denied = _expectErr(await client.loadLayouts(ctx));
    expect(denied, isA<PolicyDeniedFailure>());

    mode = 'bad-payload';
    final malformed = _expectErr(await client.loadLayouts(ctx));
    expect(malformed, isA<UnexpectedFailure>());

    markPass('REQ-10', 'MethodChannel Client & Wire Format');
  });

  test(
    'REQ-11: Endorsed platform siblings offline via fake BinaryMessenger',
    () async {
      final ctx = ZfaContext.root();
      final storage = <String, List<Object?>>{};
      var failNext = false;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_kChannel, (call) async {
            if (failNext) {
              throw PlatformException(code: 'storage_full', message: 'full');
            }
            switch (call.method) {
              case 'loadLayouts':
                return Map<String, List<Object?>>.from(storage);
              case 'saveLayout':
                final args = call.arguments as List<Object?>;
                storage[args[0]! as String] = args[1]! as List<Object?>;
                return null;
              case 'removeLayout':
                final args = call.arguments as List<Object?>;
                storage.remove(args[0]! as String);
                return null;
              case 'removeAll':
                storage.clear();
                return null;
              default:
                throw MissingPluginException(call.method);
            }
          });

      final registrars = <(String, void Function())>[
        ('android', ZuraffaDashboardAndroid.registerWith),
        ('ios', ZuraffaDashboardIOS.registerWith),
        ('macos', ZuraffaDashboardMacos.registerWith),
      ];

      for (final (name, register) in registrars) {
        failNext = false;
        register();
        expect(
          ZuraffaDashboardPlatform.instance,
          isA<MethodChannelZuraffaDashboard>(),
          reason: '$name registerWith installs MethodChannelZuraffaDashboard',
        );
        final platform = ZuraffaDashboardPlatform.instance;
        final tileWire = [_sampleTile(id: 'tile.$name').toWire()];
        _expectOk(await platform.saveLayout(_kBoardId, tileWire, ctx));
        final loaded = _expectOk(await platform.loadLayouts(ctx));
        expect(loaded[_kBoardId], hasLength(1));
        _expectOk(await platform.removeLayout(_kBoardId, ctx));
        _expectOk(await platform.removeAll(ctx));

        failNext = true;
        final failure = _expectErr(await platform.loadLayouts(ctx));
        expect(failure, isA<StorageFailure>());
        expect(failure.code, 'platform.storage_full');
      }

      markPass('REQ-11', 'Endorsed Platform Siblings Offline');
    },
  );

  test('REQ-12: Pub.dev hygiene across example packages', () {
    final readme = File('README.md').readAsStringSync();
    expect(readme, isNot(contains('A new Flutter project.')));
    expect(readme, contains('REQ-01'));
    expect(readme, contains('REQ-12'));

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains("publish_to: 'none'"));
    expect(pubspec, contains('zuraffa_core: ^8.0.0-dev.58'));

    final siblingExamples = [
      '../../zuraffa_dashboard_platform_interface/example/pubspec.yaml',
      '../../zuraffa_dashboard_android/example/pubspec.yaml',
      '../../zuraffa_dashboard_ios/example/pubspec.yaml',
      '../../zuraffa_dashboard_macos/example/pubspec.yaml',
    ];
    for (final path in siblingExamples) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: '$path must exist');
      expect(
        file.readAsStringSync(),
        contains('publish_to: none'),
        reason: '$path must set publish_to: none',
      );
    }

    markPass('REQ-12', 'Pub.dev Hygiene & Full Flow Verification');
  });
}

final class _FakePlatform extends ZuraffaDashboardPlatform {}
