import 'package:example/main.dart' as app;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_dashboard/zuraffa_dashboard.dart';

T valueOf<T>(Result<T, AppFailure> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => fail('expected Ok, got Err($failure)'),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the documented dashboard journey runs in a real host', (
    tester,
  ) async {
    final module = DashboardModule();
    final ctx = ZfaContext.root();
    expect((await module.start(ctx)).isOk, isTrue);
    final dashboards = module.service;

    // create → add → move → save (the same journey main() runs).
    var board = valueOf(
      await dashboards.create(
        id: 'main',
        title: 'Main',
        owner: 'demo-user',
        context: ctx,
      ),
    );
    board = valueOf(
      await dashboards.addTile(
        board.id,
        DashboardTile.fromTrusted(
          id: 'tile.sales',
          type: 'chart.sales',
          title: 'Sales',
          placement: TilePlacement.fromTrusted(
            row: 0,
            column: 0,
            rowSpan: 1,
            colSpan: 2,
          ),
          enabled: true,
          config: const {'metric': 'revenue'},
        ),
        ctx,
      ),
    );
    board = valueOf(
      await dashboards.moveTile(
        board.id,
        'tile.sales',
        row: 1,
        column: 1,
        context: ctx,
      ),
    );
    expect((await dashboards.save(board, ctx)).isOk, isTrue);

    // The saved layout reads back through the port snapshot.
    final layouts = valueOf(await dashboards.layouts(ctx));
    expect(layouts['main'], hasLength(1), reason: 'the save persisted');
    expect(layouts['main']!.first.placement.row, 1, reason: 'moved to row 1');

    // The host renders the board and its journey state.
    await tester.pumpWidget(app.DashboardExampleApp(service: dashboards));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('board-main')), findsOneWidget);
  });
}
