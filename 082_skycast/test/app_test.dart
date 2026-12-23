import 'package:skycast/app.dart';
import 'package:skycast/data/mock_seed.dart';
import 'package:skycast/domain/units.dart';
import 'package:skycast/domain/weather.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'skycast',
    seed: mockSeed,
    app: (s) => SkycastApp(services: s),
  );

  test('converts temperature and wind', () {
    const units = Units(fahrenheit: true, wind: WindUnit.mph, inches: true);
    expect(units.temperature(100), '212°');
    expect(units.temperature(-40), '-40°');
    expect(units.speed(16.09344), '10 mph');
    expect(units.rain(25.4), '1.00 in');
    expect(const Units().temperature(21.4), '21°');
    expect(const Units().temperature(-0.2), '0°');
  });

  test(
    'no saved city means no active city',
    () => expect(activeCity([], 'x'), isNull),
  );

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'skycast',
      seed: mockSeed,
      app: (s) => SkycastApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('switching units updates the forecast', (tester) async {
    await launch(tester);
    String feelsLike() =>
        tester.widget<Text>(find.textContaining('Feels like')).data!;
    final celsius = feelsLike();
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.tap(find.text('°F'));
    await settle(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(feelsLike(), isNot(celsius));
    await close(tester);
  });

  testWidgets('packing an item and adding another updates the count', (
    tester,
  ) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Long weekend in Oslo'));
    expect(find.textContaining('Packed 1 of'), findsOneWidget);
    await tester.open(find.text('Ski goggles'));
    expect(find.textContaining('Packed 2 of'), findsOneWidget);
    await close(tester);
  });

  testWidgets('choosing a place shows it on the Today tab', (tester) async {
    await launch(tester);
    await tester.tab(3);
    await tester.tap(find.byTooltip('Add place'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'japan');
    await settle(tester);
    await tester.tap(find.byTooltip('Add Tokyo'));
    await settle(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.open(find.text('Tokyo'));
    expect(find.text('Tokyo').hitTestable(), findsOneWidget);
    expect(find.text('Next 24 hours'), findsOneWidget);
    await close(tester);
  });
}
