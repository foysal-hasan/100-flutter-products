import 'package:nestling/app.dart';
import 'package:nestling/data/mock_seed.dart';
import 'package:nestling/presentation/widgets/slot_picker.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'nestling',
    seed: mockSeed,
    app: (s) => NestlingApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

Finder _slot() => find.descendant(
  of: find.byType(SlotPicker),
  matching: find.textContaining(' to '),
);

void main() {
  smokeTest(
    name: 'nestling',
    seed: mockSeed,
    app: (s) => NestlingApp(services: s),
  );

  testWidgets('measures a room, furnishes it and buys the plan', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.byTooltip('New room'));
    await tester.enterText(find.byKey(const ValueKey('room_name')), 'Guest');
    await tester.open(find.text('Start furnishing'));
    await tester.open(find.text('Add piece'));
    await tester.open(find.text('Wren Armchair'));
    expect(
      find.text('Everything fits and there is room to walk'),
      findsOneWidget,
    );
    await tester.open(find.textContaining('Buy, '));
    await tester.open(find.text('Plan delivery'));
    await tester.open(_slot());
    await tester.open(find.textContaining('Order, '));
    expect(find.textContaining('We come'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('dragging a piece onto another reports the overlap', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Living room').hitTestable());
    final armchair = find.byKey(const ValueKey('placement_f4-45-235'));
    await tester.drag(armchair, const Offset(100, -110));
    await settle(tester);
    expect(find.textContaining('and Wren Armchair overlap'), findsWidgets);
    await tester.open(find.byTooltip('Remove from room'));
    expect(armchair, findsNothing);
    await tester.open(find.text('Undo'));
    expect(armchair, findsOneWidget);
    await _finish(tester);
  });

  testWidgets('moves a delivery to another day', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.textContaining('We come'));
    await tester.open(find.text('Change date'));
    await tester.open(_slot());
    await tester.open(find.textContaining('Move to'));
    expect(find.textContaining('See you'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('finishes an assembly', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Ladder Bookcase'));
    expect(find.text('3 of 5 steps done'), findsOneWidget);
    await tester.open(find.text('Stand it up and fix it to the wall'));
    await tester.open(find.text('Insert pins and shelves'));
    expect(find.text('All done, sit back'), findsOneWidget);
    await _finish(tester);
  });
}
