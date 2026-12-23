import 'dart:convert';

import 'package:amora/app.dart';
import 'package:amora/data/mock_seed.dart';
import 'package:amora/domain/profile.dart';
import 'package:amora/presentation/cubits/people_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void phone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> launch(WidgetTester tester) async {
  phone(tester);
  await pumpTestApp(
    tester,
    name: 'amora',
    seed: mockSeed,
    app: (s) => AmoraApp(services: s),
  );
}

Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

PeopleCubit peopleOf(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).last).read<PeopleCubit>();

void main() {
  smokeTest(
    name: 'amora',
    seed: mockSeed,
    app: (s) => AmoraApp(services: s),
  );

  testWidgets('liking an admirer makes a match and opens a chat', (
    tester,
  ) async {
    await launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Marcus, 34').hitTestable());
    await tester.open(find.text('Like'));
    expect(find.text('You and Marcus'), findsOneWidget);
    await tester.open(find.text('Say hello'));
    await tester.enterText(find.byType(TextField).last, 'Ringo, obviously');
    await tester.tap(find.byTooltip('Send'));
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.text('Ringo, obviously'), findsOneWidget);
    expect(peopleOf(tester).byId('marcus')!.messages, hasLength(3));
    await finish(tester);
  });

  testWidgets('a pass can be undone', (tester) async {
    await launch(tester);
    final people = peopleOf(tester);
    await tester.tap(find.byTooltip('Pass'));
    await settle(tester);
    int passed() =>
        people.items.where((p) => p.decision == Decision.passed).length;
    expect(passed(), 1);
    await tester.tap(find.byTooltip('Undo last pass'));
    await settle(tester);
    expect(passed(), 0);
    await finish(tester);
  });

  testWidgets('a proposed date is accepted', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Maren'));
    await tester.open(find.byTooltip('Plan a date'));
    await tester.open(find.text('Bookshop and tea'));
    await tester.open(find.text('Ask Maren'));
    expect(find.text('Waiting for an answer'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(find.text('It is a date'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('sending a phone number asks first', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Maren'));
    await tester.enterText(find.byType(TextField).last, 'Call 07700 900 123');
    await tester.tap(find.byTooltip('Send'));
    await settle(tester);
    expect(find.text('Contact details?'), findsOneWidget);
    await tester.open(find.text('Cancel'));
    expect(peopleOf(tester).byId('maren')!.messages.last.text, isNot('Call'));
    await finish(tester);
  });

  testWidgets('a new account has to confirm its age', (tester) async {
    phone(tester);
    await pumpTestApp(
      tester,
      name: 'amora',
      seed: mockSeed,
      app: (s) => AmoraApp(services: s),
      signedIn: false,
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(AccountCubit.introKey('amora'), true);
    await preferences.setString(
      AccountCubit.userKey('amora'),
      jsonEncode({'id': 'new', 'name': 'Kim Vale', 'email': 'kim@x.example'}),
    );
    final services = await AppServices.create(
      namespace: 'amora',
      seed: mockSeed,
      latency: Duration.zero,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(AmoraApp(services: services));
    await settle(tester);
    expect(find.text('First, your age'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
    await tester.open(find.text('This is my real date of birth'));
    await tester.open(find.text('Continue'));
    expect(find.text('Choose your date of birth'), findsNWidgets(2));
    await finish(tester);
  });
}
