import 'package:keysafe/app.dart';
import 'package:keysafe/data/mock_seed.dart';
import 'package:keysafe/domain/password.dart';
import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'keysafe',
    seed: mockSeed,
    app: (s) => KeysafeApp(services: s),
  );

  test('generated passwords include every enabled set', () {
    const options = GeneratorOptions(length: 8, avoidLookalikes: true);
    for (var i = 0; i < 200; i++) {
      final password = generatePassword(options);
      expect(password, hasLength(8));
      for (final set in options.sets) {
        expect(password.split('').any(set.contains), isTrue);
      }
      expect(password, isNot(contains(RegExp('[Il1O0o|]'))));
    }
  });

  test('strength reflects length, variety and common words', () {
    expect(strengthOf(''), Strength.weak);
    expect(strengthOf('password2024'), Strength.weak);
    expect(strengthOf('aaaaaaaaaaaaaaaaaaaa'), Strength.weak);
    expect(strengthOf(r'vT7#kLm2!qRz9@Xw4b'), Strength.strong);
  });

  testWidgets('PIN locks and unlocks the vault', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'keysafe',
      seed: mockSeed,
      app: (s) => KeysafeApp(services: s),
    );
    Future<void> enter(String pin) async {
      for (final digit in pin.split('')) {
        await tester.tap(find.byKey(ValueKey('pin_$digit')));
        await tester.pump();
      }
      await settle(tester);
    }

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.tap(find.text('PIN lock'));
    await settle(tester);
    await enter('2580');
    await enter('2580');
    await tester.tap(find.text('Lock now'));
    await settle(tester);
    expect(find.text('KeySafe is locked'), findsOneWidget);
    await enter('1111');
    expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
    await enter('2580');
    expect(find.text('KeySafe is locked'), findsNothing);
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
      name: 'keysafe',
      seed: mockSeed,
      app: (s) => KeysafeApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('the unencrypted-demo warning is on the first screen', (
    tester,
  ) async {
    await launch(tester);
    expect(find.textContaining('stored unencrypted'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a trashed item can be restored from the trash', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'bookcove');
    await settle(tester);
    await tester.tap(find.text('Bookcove'));
    await settle(tester);
    await tester.tap(find.byTooltip('Move to trash'));
    await settle(tester);
    expect(find.text('Nothing found'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.open(find.text('Trash'));
    expect(find.text('Bookcove'), findsOneWidget);
    await tester.tap(find.text('Restore').last);
    await settle(tester);
    expect(find.text('Bookcove'), findsNothing);
    await close(tester);
  });

  testWidgets('changing a password keeps the old one in the history', (
    tester,
  ) async {
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'grocerly');
    await settle(tester);
    await tester.tap(find.text('Grocerly'));
    await settle(tester);
    expect(find.textContaining('Weak.'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit'));
    await settle(tester);
    await tester.open(find.byTooltip('Generate password'));
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.textContaining('Weak.'), findsNothing);
    expect(find.text('Earlier passwords'), findsOneWidget);
    await close(tester);
  });
}
