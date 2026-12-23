import 'support/test_app.dart';
import 'package:unitly/app.dart';
import 'package:unitly/data/mock_seed.dart';
import 'package:unitly/domain/units.dart';

void main() {
  smokeTest(
    name: 'unitly',
    seed: mockSeed,
    app: (s) => UnitlyApp(services: s),
  );

  String run(UnitCategory c, double v, String from, String to) =>
      formatValue(convert(v, c.unit(from), c.unit(to)));

  test('converts known values', () {
    expect(run(UnitCategory.length, 1, 'mi', 'km'), '1.609344');
    expect(run(UnitCategory.temperature, 100, '°C', '°F'), '212');
    expect(run(UnitCategory.temperature, 0, 'K', '°C'), '-273.15');
    expect(run(UnitCategory.temperature, 32, '°F', '°C'), '0');
    expect(run(UnitCategory.data, 1, 'B', 'bit'), '8');
  });

  test('every unit round-trips', () {
    expect(UnitCategory.values.length, greaterThanOrEqualTo(10));
    for (final category in UnitCategory.values) {
      for (final unit in category.units) {
        final there = convert(12.5, category.units.first, unit);
        expect(convert(there, unit, category.units.first), closeTo(12.5, 1e-6));
      }
    }
  });

  testWidgets('edits either side of a conversion', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'unitly',
      seed: mockSeed,
      app: (s) => UnitlyApp(services: s),
    );
    await tester.open(find.text('Length'));
    await settle(tester);
    String text(String key) =>
        tester.widget<TextField>(find.byKey(ValueKey(key))).controller!.text;
    await tester.enterText(find.byKey(const ValueKey('from_field')), '2500');
    await tester.pump();
    expect(text('to_field'), '2.5');
    await tester.enterText(find.byKey(const ValueKey('to_field')), '3');
    await tester.pump();
    expect(text('from_field'), '3000');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'unitly',
      seed: mockSeed,
      app: (s) => UnitlyApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('a typed sentence is converted and saved', (tester) async {
    await launch(tester);
    await tester.enterText(
      find.byKey(const ValueKey('query')),
      '5 ft 11 in to cm',
    );
    await settle(tester);
    expect(find.text('180.34 cm'), findsOneWidget);
    await tester.open(find.text('180.34 cm'));
    await tester.open(find.text('Save'));
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.tab(3);
    expect(find.text('5.91667 ft = 180.34 cm'), findsOneWidget);
    await close(tester);
  });

  testWidgets('removing a measurement can be undone', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Suitcase weight'));
    expect(find.text('14.39 kg'), findsOneWidget);
    await tester.open(find.byTooltip('Remove Shoes'));
    expect(find.text('12.69 kg'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('14.39 kg'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a unit in use cannot be deleted', (tester) async {
    await launch(tester);
    await tester.open(find.text('My own units'));
    await tester.open(find.text('My step'));
    await tester.tap(find.byTooltip('Edit unit'));
    await settle(tester);
    await tester.tap(find.byTooltip('Delete unit'));
    await settle(tester);
    expect(find.text('Still used in Morning walks'), findsOneWidget);
    await close(tester);
  });
}
