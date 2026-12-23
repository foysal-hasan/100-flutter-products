import 'package:threadly/app.dart';
import 'package:threadly/data/mock_seed.dart';
import 'package:threadly/presentation/cubits/notes_cubit.dart';

import 'support/test_app.dart';

Future<void> launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'threadly',
    seed: mockSeed,
    app: (s) => ThreadlyApp(services: s),
  );
}

Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

NotesCubit notesOf(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).last).read<NotesCubit>();

void main() {
  smokeTest(
    name: 'threadly',
    seed: mockSeed,
    app: (s) => ThreadlyApp(services: s),
  );

  testWidgets('a thread of two is posted and can be undone', (tester) async {
    await launch(tester);
    await tester.open(find.byTooltip('Compose'));
    await tester.enterText(find.byType(TextField).last, 'Hello threads');
    await tester.open(find.byTooltip('Add another note'));
    await tester.enterText(find.byType(TextField).last, 'And goodbye');
    await tester.open(find.text('Post all'));
    final notes = notesOf(tester);
    final last = notes.items.first;
    expect(last.body, 'And goodbye');
    expect(notes.byId(last.parentId!)!.body, 'Hello threads');
    expect(find.text('Thread of 2 posted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(notes.byId(last.id), isNull);
    await finish(tester);
  });

  testWidgets('leaving a note offers to keep it as a draft', (tester) async {
    await launch(tester);
    await tester.open(find.byTooltip('Compose'));
    await tester.enterText(find.byType(TextField).last, 'Half a thought');
    await settle(tester);
    await tester.open(find.byTooltip('Close'));
    await tester.open(find.text('Save draft'));
    await tester.tab(3);
    await tester.open(find.text('Drafts 3'));
    expect(find.text('Half a thought'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('voting reveals the result', (tester) async {
    await launch(tester);
    await tester.tab(1);
    await tester.enterText(find.byType(TextField).first, 'finished notebook');
    await settle(tester);
    expect(find.textContaining('1,159 votes'), findsOneWidget);
    await tester.open(find.text('Shelve it, reread it').hitTestable());
    expect(find.textContaining('1,160 votes'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
    await finish(tester);
  });
}
