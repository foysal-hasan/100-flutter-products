import 'support/test_app.dart';
import 'package:railmate/app.dart';
import 'package:railmate/data/mock_seed.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'railmate',
  seed: mockSeed,
  app: (s) => RailmateApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'railmate',
    seed: mockSeed,
    app: (s) => RailmateApp(services: s),
  );

  testWidgets('buys a ticket', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Find trains'));
    await tester.open(find.textContaining('platform'));
    await tester.open(find.text('Choose seats'));
    await tester.open(find.text('Change'));
    final seat = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && '${w.key}'.contains('seat_'),
    );
    await tester.open(seat.last);
    await tester.open(find.textContaining('in coach'));
    await tester.open(find.textContaining(r'Pay $'));
    expect(find.text('Your ticket is ready'), findsOneWidget);
    expect(find.text('Your trains', skipOffstage: false), findsOneWidget);
    await _close(tester);
  });

  testWidgets('claims money back for a late train', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Wallet'));
    await settle(tester);
    await tester.tap(find.text('History'));
    await settle(tester);
    await tester.open(find.text('Claim'));
    await tester.open(find.textContaining('minutes late'));
    await tester.open(find.text('I travelled on this train'));
    await tester.open(find.text('Send claim'));
    expect(find.textContaining('delay compensation claimed'), findsOneWidget);
    await _close(tester);
  });
}
