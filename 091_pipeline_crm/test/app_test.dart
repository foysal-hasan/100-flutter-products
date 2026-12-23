import 'package:pipeline_crm/app.dart';
import 'package:pipeline_crm/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _start(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844) * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'pipeline_crm',
    seed: mockSeed,
    app: (s) => PipelineCrmApp(services: s),
  );
}

Future<void> _stop(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _openDeal(WidgetTester t, String title) async {
  await t.open(find.byTooltip('Search'));
  await t.enterText(find.byType(TextField).last, title);
  await settle(t);
  await t.open(find.widgetWithText(InkWell, title));
}

void main() {
  smokeTest(
    name: 'pipeline_crm',
    seed: mockSeed,
    app: (s) => PipelineCrmApp(services: s),
  );

  testWidgets('moves a deal to another stage from its detail page', (t) async {
    await _start(t);
    await _openDeal(t, 'Energy dashboard');
    await t.open(find.text('Proposal'));
    expect(find.textContaining('55% likely'), findsOneWidget);
    await t.open(find.text('Timeline'));
    expect(find.text('Moved Energy dashboard to Proposal'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('a rep needs a manager for a large discount', (t) async {
    await _start(t);
    await _openDeal(t, 'Warehouse sensors');
    await t.open(find.text('Quotes'));
    await t.open(find.text('Q-1007'));
    expect(find.text('Approve'), findsNothing);
    expect(find.textContaining('Waiting for a sales manager'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('accepting a quote wins the deal at the quoted value', (t) async {
    await _start(t);
    await _openDeal(t, 'Fleet tracking rollout');
    await t.open(find.text('Quotes'));
    await t.open(find.text('Q-1006'));
    await t.open(find.text('Mark accepted'));
    await t.pageBack();
    await settle(t);
    expect(find.text('Won'), findsWidgets);
    expect(find.text(r'$46,699'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('a new deal can be created and appears on the board', (t) async {
    await _start(t);
    await t.tab(1);
    await t.open(find.text('Deal'));
    await t.open(find.text('Create deal'));
    expect(find.text('Required'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).at(0), 'Dock scheduling');
    await t.enterText(find.byType(TextFormField).at(1), '12500');
    await t.open(find.text('Contact'));
    await t.open(find.textContaining('Amara Obi').last);
    await t.open(find.text('Create deal'));
    await t.enterText(find.byType(TextField).first, 'Dock');
    await settle(t);
    expect(find.text('Dock scheduling'), findsOneWidget);
    await _stop(t);
  });
}
