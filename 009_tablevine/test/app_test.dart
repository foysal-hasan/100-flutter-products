import 'package:tablevine/app.dart';
import 'package:tablevine/data/mock_seed.dart';
import 'package:tablevine/domain/clock.dart';
import 'package:tablevine/presentation/widgets/slot_chips.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 12, 16, 15);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 1300)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'tablevine',
    seed: mockSeed,
    app: (s) => TableVineApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  Clock.now = () => _now;
  setUp(() => Clock.now = () => _now);

  smokeTest(
    name: 'tablevine',
    seed: mockSeed,
    app: (s) => TableVineApp(services: s),
  );

  testWidgets('books a table and finds it under bookings', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Meze Hour'));
    await tester.open(find.textContaining('Reserve, tables from'));
    await tester.open(
      find
          .descendant(
            of: find.byType(SlotChips).last,
            matching: find.byType(InkWell),
          )
          .last,
    );
    await tester.open(find.text('Celebration'));
    await tester.open(find.text('Confirm booking'));
    expect(find.text('The table is yours.'), findsOneWidget);
    await tester.open(find.text('Back to restaurants'));
    await tester.tab(2);
    expect(find.text('Meze Hour'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('cancels a booking without a fee', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Osteria Filo'));
    await tester.open(find.text('Cancel'));
    expect(find.textContaining('There is no charge.'), findsOneWidget);
    await tester.open(find.text('Cancel booking'));
    expect(find.textContaining('Cancelled Today'), findsOneWidget);
    await tester.open(find.byType(BackButton));
    expect(find.text('Osteria Filo'), findsNothing);
    await _close(tester);
  });

  testWidgets('a sold out evening cannot be booked', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Oysters and thunder'));
    final button = find.widgetWithText(FilledButton, 'Sold out');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await _close(tester);
  });
}
