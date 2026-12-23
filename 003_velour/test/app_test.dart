import 'package:velour/app.dart';
import 'package:velour/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'velour',
    seed: mockSeed,
    app: (s) => VelourApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'velour',
    seed: mockSeed,
    app: (s) => VelourApp(services: s),
  );

  testWidgets('settles the open trial, then the wardrobe grows', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(4);
    await tester.open(find.text('Your trial box is waiting'));
    await tester.open(find.text('Decide what stays'));
    await tester.open(find.text('Send back').last);
    await tester.open(find.text('Keep 2, send back 1'));
    expect(find.text('Kept 2 of 3'), findsOneWidget);
    expect(find.text(r'$960.00'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(2);
    await tester.open(find.text('Pieces'));
    expect(find.text('9 pieces, worn 55 times'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('buys a piece with tailoring', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.enterText(find.byType(TextField).hitTestable(), 'rollneck');
    await settle(tester);
    await tester.open(find.text('Ribbed Rollneck').hitTestable());
    await tester.open(find.text('M'));
    await tester.open(find.text('Add to bag'));
    await tester.open(find.text('View bag'));
    await tester.open(find.textContaining('Tailor to me'));
    expect(find.text(r'$360.00'), findsOneWidget);
    await tester.open(find.text('Checkout'));
    await tester.open(find.textContaining('Place order'));
    expect(find.text('Thank you'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('books a stylist', (tester) async {
    await _launch(tester);
    await tester.tab(4);
    await tester.open(find.text('Styling appointments'));
    await tester.open(find.text('Book an appointment'));
    await tester.open(
      find.byWidgetPredicate(
        (w) =>
            w is ChoiceChip &&
            w.label is Text &&
            RegExp(r'^\d\d:\d\d$').hasMatch((w.label as Text).data ?? ''),
      ),
    );
    await tester.open(find.textContaining(RegExp(r'^Book \w{3}, ')));
    expect(find.text('Coming up'), findsOneWidget);
    await _finish(tester);
  });
}
