import 'package:packlight/app.dart';
import 'package:packlight/data/mock_seed.dart';
import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'packlight',
  seed: mockSeed,
  app: (s) => PacklightApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'packlight',
    seed: mockSeed,
    app: (s) => PacklightApp(services: s),
  );

  testWidgets('checks off an item', (tester) async {
    await _launch(tester);
    final before =
        find.textContaining('packed').evaluate().first.widget as Text;
    await tester.tap(find.text('Island week'));
    await settle(tester);
    await tester.open(find.text('Shampoo'));
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    final after = find.textContaining('packed').evaluate().first.widget as Text;
    expect(after.data, isNot(before.data));
    await _close(tester);
  });

  testWidgets('a new trip writes its own list', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('New trip'));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('tripName')),
      'Snow school',
    );
    await tester.tap(find.text('Winter'));
    await settle(tester);
    await tester.open(find.text('Create the list'));
    expect(find.text('Snow school'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Snow boots'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Snow boots'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('packing mode goes item by item to the end', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Island week'));
    await settle(tester);
    await tester.tap(find.text('Start packing'));
    await settle(tester);
    for (var i = 0; i < 40 && find.text('Done').evaluate().isEmpty; i++) {
      await tester.tap(find.text('It is in'));
      await settle(tester);
    }
    expect(find.text('Zipped and ready'), findsOneWidget);
    await _close(tester);
  });
}
