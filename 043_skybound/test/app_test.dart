import 'support/test_app.dart';
import 'package:skybound/app.dart';
import 'package:skybound/data/mock_seed.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'skybound',
  seed: mockSeed,
  app: (s) => SkyboundApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'skybound',
    seed: mockSeed,
    app: (s) => SkyboundApp(services: s),
  );

  testWidgets('books a round trip', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Search flights'));
    await tester.open(find.text('Coral Wings'));
    await tester.open(find.text('Nordlys'));
    await tester.open(find.text('Flex'));
    await tester.open(find.text('Continue'));
    await tester.open(find.text('Seats'));
    await tester.open(find.text('Next flight'));
    await tester.open(find.text('Extras'));
    await tester.open(find.text('Review'));
    await tester.open(find.textContaining('I accept the Flex'));
    await tester.open(find.text('Pay now'));
    expect(find.text('1 traveller, Economy Flex'), findsOneWidget);
    expect(find.textContaining('Your reference is'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('checks in and shows a pass per traveller', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Trips'));
    await settle(tester);
    await tester.open(find.text('SKY7Q2'));
    await tester.open(find.text('Check in'));
    expect(find.text('Boarding pass'), findsOneWidget);
    expect(find.text('14A'), findsOneWidget);
    await tester.tap(find.text('Noor'));
    await settle(tester);
    expect(find.text('14B'), findsOneWidget);
    await _close(tester);
  });
}
