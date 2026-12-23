import 'package:staffly/app.dart';
import 'package:staffly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _start(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844) * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'staffly',
    seed: mockSeed,
    app: (s) => StafflyApp(services: s),
  );
}

Future<void> _stop(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'staffly',
    seed: mockSeed,
    app: (s) => StafflyApp(services: s),
  );

  testWidgets('approving leave removes it from the list and can be undone', (
    t,
  ) async {
    await _start(t);
    await t.tab(2);
    await t.open(find.byTooltip('Requests to decide'));
    expect(find.text('To decide (2)'), findsOneWidget);
    expect(find.text('Moving house'), findsOneWidget);
    await t.open(find.text('Approve').first);
    expect(find.text('To decide (1)'), findsOneWidget);
    await t.open(find.text('Undo'));
    expect(find.text('To decide (2)'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('employees see neither requests nor private details', (t) async {
    await _start(t);
    await t.open(find.byTooltip('Settings'));
    await t.open(find.text('Working as'));
    await t.open(find.text('Employee'));
    expect(find.text('Audit trail'), findsNothing);
    await t.pageBack();
    await settle(t);
    await t.tab(2);
    expect(find.byTooltip('Requests to decide'), findsNothing);
    await t.tab(1);
    await t.enterText(find.byType(TextField).first, 'Rafael');
    await settle(t);
    await t.open(find.text('Rafael Couto'));
    expect(find.text('Open timesheet'), findsNothing);
    expect(find.textContaining('+1 555'), findsNothing);
    await _stop(t);
  });

  testWidgets('HR adds an employee who gets an onboarding checklist', (
    t,
  ) async {
    await _start(t);
    await t.open(find.byTooltip('Settings'));
    await t.open(find.text('Working as'));
    await t.open(find.text('HR admin'));
    await t.pageBack();
    await settle(t);
    await t.tab(1);
    await t.open(find.text('Add'));
    await t.enterText(find.byType(TextFormField).at(0), 'Vera Lindholm');
    await t.enterText(find.byType(TextFormField).at(1), 'Data Analyst');
    await t.open(find.widgetWithText(TextFormField, 'Email'));
    await t.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'vera@example.com',
    );
    await t.open(find.text('Add employee'));
    await t.enterText(find.byType(TextField).first, 'Vera');
    await settle(t);
    await t.open(find.widgetWithText(InkWell, 'Vera Lindholm'));
    expect(find.text('Onboarding'), findsOneWidget);
    expect(find.text('0 of 7'), findsOneWidget);
    await _stop(t);
  });
}
