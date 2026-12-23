import 'package:timesheet_pro/app.dart';
import 'package:timesheet_pro/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'timesheet_pro',
  seed: mockSeed,
  app: (s) => TimesheetProApp(services: s),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await settle(tester);
  await tester.tap(finder.first);
  await settle(tester);
}

void main() {
  smokeTest(
    name: 'timesheet_pro',
    seed: mockSeed,
    app: (s) => TimesheetProApp(services: s),
  );

  testWidgets('starts and stops a timer', (tester) async {
    await _launch(tester);
    expect(find.text('No timer running'), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.play_circle_outline_rounded));
    await tester.drag(find.text('Start tracking'), const Offset(0, 500));
    await settle(tester);
    await _tap(tester, find.text('Stop'));
    await tester.drag(find.text('Start tracking'), const Offset(0, 500));
    await settle(tester);
    expect(find.text('No timer running'), findsOneWidget);
    expect(find.textContaining('Logged'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('invoicing locks the work and voiding releases it', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('Invoices'));
    await _tap(tester, find.widgetWithText(ListTile, 'Calder Freight'));
    await _tap(tester, find.textContaining('Create INV-'));
    expect(find.text('Mark as sent'), findsOneWidget);
    await _tap(tester, find.text('Mark as sent'));
    expect(find.text('Mark as paid'), findsOneWidget);
    await _tap(tester, find.byTooltip('Void invoice'));
    await _tap(tester, find.text('Void'));
    expect(find.textContaining('INV-0047'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Calder Freight'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a submitted week locks and can be reopened', (tester) async {
    await _launch(tester);
    await _tap(tester, find.text('Timesheet').last);
    await _tap(tester, find.byTooltip('Previous week'));
    await _tap(tester, find.text('Submit week'));
    await _tap(tester, find.text('Submit'));
    expect(find.text('Reopen week'), findsOneWidget);
    await _tap(tester, find.text('Reopen week'));
    expect(find.text('Submit week'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
