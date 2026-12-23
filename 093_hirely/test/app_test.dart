import 'package:hirely/app.dart';
import 'package:hirely/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _start(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844) * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'hirely',
    seed: mockSeed,
    app: (s) => HirelyApp(services: s),
  );
}

Future<void> _stop(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'hirely',
    seed: mockSeed,
    app: (s) => HirelyApp(services: s),
  );

  testWidgets('applying takes three steps and shows up as active', (t) async {
    await _start(t);
    await t.tab(1);
    await t.enterText(find.byType(TextField).first, 'Flutter Developer');
    await settle(t);
    await t.open(find.widgetWithText(InkWell, 'Flutter Developer'));
    await t.open(find.text('Apply now'));
    await t.open(find.text('Continue'));
    await t.open(find.text('Continue'));
    expect(find.text('Required'), findsNWidgets(2));
    await t.enterText(find.byType(TextFormField).at(0), 'In March');
    await t.enterText(find.byType(TextFormField).at(1), 'The courier app');
    await t.open(find.text('Continue'));
    await t.open(find.text('Send application'));
    await t.open(find.text('Track this application'));
    expect(find.text('Application'), findsOneWidget);
    await t.pageBack();
    await settle(t);
    expect(find.text('View your application'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('withdrawing can be undone', (t) async {
    await _start(t);
    await t.tab(2);
    await t.open(find.text('QA Engineer'));
    await t.open(find.text('Update status'));
    await t.open(find.text('Withdraw my application'));
    expect(find.text('Withdrawn'), findsWidgets);
    await t.open(find.text('Undo'));
    expect(find.text('Withdrawn'), findsNothing);
    await _stop(t);
  });

  testWidgets('adding a missing skill raises the match score', (t) async {
    await _start(t);
    await t.tab(1);
    await t.enterText(find.byType(TextField).first, 'Senior Mobile Engineer');
    await settle(t);
    await t.open(find.widgetWithText(InkWell, 'Senior Mobile Engineer'));
    expect(find.text('76'), findsOneWidget);
    await t.open(find.text('Add a skill you have'));
    await t.open(find.textContaining('Swift ('));
    await t.pageBack();
    await settle(t);
    expect(find.text('88'), findsOneWidget);
    await _stop(t);
  });
}
