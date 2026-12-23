import 'support/test_app.dart';
import 'package:stayza/app.dart';
import 'package:stayza/data/mock_seed.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'stayza',
  seed: mockSeed,
  app: (s) => StayzaApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'stayza',
    seed: mockSeed,
    app: (s) => StayzaApp(services: s),
  );

  testWidgets('books a stay', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Glass cabin above the fjord').first);
    await settle(tester);
    await tester.tap(find.text('Choose dates'));
    await settle(tester);
    await tester.tap(find.text('Use dates'));
    await settle(tester);
    await tester.tap(find.textContaining('Pay \$'));
    await settle(tester);
    expect(find.text('Bergen is yours'), findsOneWidget);
    await tester.open(find.text('View trip'));
    expect(find.text('Receipt', skipOffstage: false), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Trips'));
    await settle(tester);
    expect(find.text('Bergen'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('cancelling a stay refunds it', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Trips'));
    await settle(tester);
    await tester.open(find.text('Bled'));
    await tester.open(find.text('Cancel stay'));
    await tester.open(find.text('Cancel this stay'));
    await tester.scrollUntilVisible(
      find.text(r'Cancelled, $510.40 refunded'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text(r'Cancelled, $510.40 refunded'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the listing answers common questions', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Messages'));
    await settle(tester);
    await tester.open(find.text('Matej Kovac'));
    await tester.enterText(
      find.byKey(const ValueKey('messageText')),
      'Can I bring my dog?',
    );
    await tester.tap(find.byTooltip('Send'));
    await settle(tester);
    expect(find.text('Yes, pets are welcome here.'), findsOneWidget);
    await _close(tester);
  });
}
