import 'package:petpals/app.dart';
import 'package:petpals/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'petpals',
    seed: mockSeed,
    app: (s) => PetPalsApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  smokeTest(
    name: 'petpals',
    seed: mockSeed,
    app: (s) => PetPalsApp(services: s),
  );

  testWidgets('two open applications block a third', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Biscuit'));
    await tester.open(find.text('Apply for Biscuit'));
    expect(find.text('You can have 2 open applications'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('withdraws, then applies for another pet', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Juno'));
    await tester.tap(find.text('Withdraw'));
    await settle(tester);
    await tester.tap(find.text('Withdraw').last);
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(0);
    await tester.open(find.text('Biscuit'));
    await tester.open(find.text('Apply for Biscuit'));
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'We walk every morning and work from home.',
    );
    await tester.open(find.byType(Checkbox));
    await tester.open(find.text('Send application'));
    expect(find.text('Received'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('bringing a pet home starts its care plan', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Olive'));
    await tester.open(find.text('Bring Olive home'));
    expect(find.text('Welcome home, Olive'), findsOneWidget);
    expect(find.text('Register the microchip in your name'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(2);
    expect(find.text('Olive', skipOffstage: false), findsWidgets);
    await _close(tester);
  });

  testWidgets('finishing care plans the next date and can be undone', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(2);
    expect(find.text('Overdue'), findsOneWidget);
    await tester.open(find.byTooltip('Mark Worming tablet done'));
    expect(find.text('Overdue'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Overdue'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('blocking a neighbour hides their alerts', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Puppies for sale, cheap'));
    await tester.open(find.byTooltip('Alert options'));
    await tester.tap(find.text('Block Vince Carrow'));
    await settle(tester);
    await tester.tap(find.text('Block'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Puppies for sale, cheap'), findsNothing);
    await _close(tester);
  });
}
