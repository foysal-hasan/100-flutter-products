import 'package:calcify/app.dart';
import 'package:calcify/data/mock_seed.dart';
import 'package:calcify/domain/expression.dart';
import 'package:calcify/presentation/widgets/sheet_editor.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'calcify',
    seed: mockSeed,
    app: (s) => CalcifyApp(services: s),
  );

  const cases = {
    '2+3×4': '14',
    '(2+3)×4': '20',
    '10−4−3': '3',
    '2^3^2': '512',
    '−2^2': '-4',
    '2^−1': '0.5',
    '8÷4÷2': '1',
    '0.1+0.2': '0.3',
    '200+10%': '220',
    '200×10%': '20',
    '2(3+4)': '14',
    '2π': '6.28318530718',
    '5!': '120',
    '√16+1': '5',
    'sin(30)': '0.5',
    'cos(90)': '0',
    'log(1000)': '3',
    '3×(2+1': '9',
    '1000000': '1000000',
  };
  for (final MapEntry(:key, :value) in cases.entries) {
    test('$key = $value', () => expect(formatResult(evaluate(key)), value));
  }

  test('rejects invalid input', () {
    for (final bad in [
      '',
      '1÷0',
      '2+',
      '√(−4)',
      'tan(90)',
      '1.2.3)',
      '(−3)!',
    ]) {
      expect(() => evaluate(bad), throwsFormatException, reason: bad);
    }
  });

  test('radians', () => expect(evaluate('sin(π÷2)', degrees: false), 1));

  testWidgets('calculates and records history', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'calcify',
      seed: mockSeed,
      app: (s) => CalcifyApp(services: s),
    );
    await tester.tap(find.byTooltip('Scientific mode'));
    await settle(tester);
    for (final key in ['7', '+', '8', '×', '2', '=']) {
      await tester.tap(find.byKey(ValueKey('key_$key')));
      await tester.pump();
    }
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('expression'))).data,
      '23',
    );
    await tester.tap(find.byKey(const ValueKey('nav_3')));
    await settle(tester);
    expect(find.text('7+8×2'), findsOneWidget);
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
      name: 'calcify',
      seed: mockSeed,
      app: (s) => CalcifyApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('variables and the last answer work in expressions', (
    tester,
  ) async {
    await launch(tester);
    String shown() =>
        tester.widget<Text>(find.byKey(const ValueKey('expression'))).data!;
    Future<void> press(String key) async {
      await tester.tap(find.byKey(ValueKey('key_$key')));
      await tester.pump();
    }

    await tester.tap(find.widgetWithText(ActionChip, 'rent'));
    for (final key in ['×', '2', '=']) {
      await press(key);
    }
    expect(shown(), '2,400');
    await press('C');
    await tester.tap(find.widgetWithText(ActionChip, 'ans'));
    await press('+');
    await press('1');
    await press('=');
    expect(shown(), '2,401');
    await close(tester);
  });

  testWidgets('editing a sheet recalculates it', (tester) async {
    await launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Road trip fuel'));
    await tester.enterText(
      find.descendant(
        of: find.byType(SheetEditor),
        matching: find.byType(TextField),
      ),
      'a = 20\na × 3',
    );
    await settle(tester);
    expect(find.text('60'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('60'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a history result goes back to the calculator', (tester) async {
    await launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Chairs for the studio'));
    await tester.open(find.text('Use result'));
    expect(find.byKey(const ValueKey('expression')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('expression'))).data,
      '3,747',
    );
    await close(tester);
  });
}
