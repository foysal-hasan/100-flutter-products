import 'package:daybook/app.dart';
import 'package:daybook/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'daybook',
  seed: mockSeed,
  app: (s) => DaybookApp(services: s),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await settle(tester);
  await tester.tap(finder.first);
  await settle(tester);
}

void main() {
  smokeTest(
    name: 'daybook',
    seed: mockSeed,
    app: (s) => DaybookApp(services: s),
  );

  testWidgets('sets a passcode, locks and unlocks', (tester) async {
    await _launch(tester);
    Future<void> enter(String digit) async {
      for (var i = 0; i < 4; i++) {
        await tester.ensureVisible(find.byKey(ValueKey('pad_$digit')));
        await tester.tap(find.byKey(ValueKey('pad_$digit')));
        await tester.pump();
      }
      await settle(tester);
    }

    await _tap(tester, find.byTooltip('Settings'));
    await _tap(tester, find.text('Passcode lock'));
    await enter('4');
    await enter('4');
    await _tap(tester, find.text('Lock now'));
    expect(find.text('Your diary is locked'), findsOneWidget);
    await enter('1');
    expect(find.text('Wrong passcode'), findsOneWidget);
    await enter('4');
    expect(find.text('Your diary is locked'), findsNothing);
    expect(find.text('Lock now'), findsOneWidget);
  });

  testWidgets('an unfinished entry returns as a draft, then saves', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.byTooltip('Write an entry'));
    await tester.enterText(
      find.byKey(const ValueKey('body')),
      'The kettle sang in B flat this morning',
    );
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    await _tap(tester, find.text('Continue your draft'));
    await _tap(tester, find.text('Save'));
    expect(find.text('Continue your draft'), findsNothing);
    await _tap(tester, find.byTooltip('Search'));
    await tester.enterText(find.byType(TextField).first, 'b flat');
    await settle(tester);
    // The missing title is taken from the first words.
    expect(find.text('The kettle sang in B'), findsOneWidget);
  });

  testWidgets('leaving a changed entry asks first', (tester) async {
    await _launch(tester);
    await _tap(tester, find.byTooltip('Search'));
    await tester.enterText(find.byType(TextField).first, 'heron');
    await settle(tester);
    await _tap(tester, find.text('A long walk home'));
    await _tap(tester, find.byTooltip('Edit entry'));
    await tester.enterText(find.byKey(const ValueKey('title')), 'Changed');
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Discard changes?'), findsOneWidget);
    await _tap(tester, find.text('Discard'));
    expect(find.text('A long walk home'), findsOneWidget);
  });

  testWidgets('a due letter opens once, a sealed one stays shut', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('A letter can be opened'));
    await _tap(tester, find.text('Before the spring concert'));
    expect(find.textContaining('Sealed for'), findsOneWidget);
    await _tap(tester, find.text('To me, after the first winter here'));
    expect(find.text('Answer in your diary'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Ready to open'), findsNothing);
  });
}
