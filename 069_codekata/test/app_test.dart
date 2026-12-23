import 'package:codekata/app.dart';
import 'package:codekata/data/mock_seed.dart';
import 'package:codekata/domain/auto_indent.dart';
import 'package:codekata/domain/challenge.dart';
import 'package:codekata/domain/highlighter.dart';
import 'package:codekata/domain/kata.dart';
import 'package:codekata/domain/progress.dart';
import 'package:codekata/presentation/widgets/code_editor.dart';

import 'support/test_app.dart';

Challenge _challenge(String id, Difficulty difficulty) => Challenge(
  id: id,
  title: id,
  topic: '',
  difficulty: difficulty,
  description: '',
  functionName: 'f',
  starter: '',
  tests: const [],
  hints: const ['a', 'b', 'c'],
  solution: '',
  lesson: '',
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'codekata',
    seed: mockSeed,
    app: (s) => CodekataApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  smokeTest(
    name: 'codekata',
    seed: mockSeed,
    app: (s) => CodekataApp(services: s),
  );

  final now = DateTime(2026, 3, 10, 9);

  group('highlighter', () {
    test('classifies tokens and preserves the source', () {
      const code = "const x = go('a', 42); // done";
      final tokens = tokenize(code);
      expect(tokens.map((t) => t.text).join(), code);
      expect(tokens.first, (text: 'const', kind: TokenKind.keyword));
      expect(tokens, contains((text: 'go', kind: TokenKind.call)));
      expect(tokens, contains((text: "'a'", kind: TokenKind.string)));
      expect(tokens.last, (text: '// done', kind: TokenKind.comment));
    });

    test('knows that comments differ between languages', () {
      bool comments(String code, String language) => tokenize(
        code,
        language: language,
      ).any((t) => t.kind == TokenKind.comment);
      expect(comments('7 // 2', 'Python'), isFalse);
      expect(comments('x # note', 'Python'), isTrue);
      expect(comments('i--; j', 'JavaScript'), isFalse);
      expect(comments('SELECT 1 -- one', 'SQL'), isTrue);
    });
  });

  group('auto indent', () {
    test('goes deeper after a brace and moves the closing one down', () {
      const text = 'if (a) {\n}';
      final edit = afterNewLine(text, 9);
      expect(edit.text, 'if (a) {\n  \n}');
      expect(edit.cursor, 11);
    });

    test('keeps the level and steps out for a closing brace', () {
      expect(afterNewLine('  a;\n', 5).text, '  a;\n  ');
      final edit = afterClosingBrace('{\n    }', 7);
      expect(edit.text, '{\n  }');
      expect(edit.cursor, 5);
      expect(afterClosingBrace('  a }', 5).text, '  a }');
    });
  });

  group('recall', () {
    test('moves up only when due and falls to zero on a mistake', () {
      var r = Recall(id: '1', due: now).answered(correctly: true, now: now);
      expect(r.box, 1);
      expect(r.due, DateTime(2026, 3, 11));
      final early = r.answered(correctly: true, now: now);
      expect(early.box, 1);
      expect(early.due, r.due);
      r = r.answered(correctly: true, now: DateTime(2026, 3, 11, 22));
      expect(r.box, 2);
      expect(r.due, DateTime(2026, 3, 14));
      r = r.answered(correctly: false, now: DateTime(2026, 3, 12));
      expect(r.box, 0);
      expect(r.isDue(DateTime(2026, 3, 12)), isTrue);
      expect((r.seen, r.correct), (3, 2));
    });

    test('starring an unseen question does not make it due', () {
      final r = Recall(id: '1', due: now).copyWith(isStarred: true);
      expect(r.isDue(now), isFalse);
    });
  });

  test('hints cost points and a revealed solution earns none', () {
    final challenge = _challenge('a', Difficulty.medium);
    Attempt attempt({int hints = 0, bool saw = false, bool solved = true}) =>
        Attempt(
          id: 'a',
          code: '',
          updatedAt: now,
          hintsUsed: hints,
          sawSolution: saw,
          solvedAt: solved ? now : null,
        );
    expect(pointsFor(challenge, attempt()), 40);
    expect(pointsFor(challenge, attempt(hints: 2)), 24);
    expect(pointsFor(challenge, attempt(saw: true)), 0);
    expect(pointsFor(challenge, attempt(solved: false)), 0);
    expect(pointsFor(challenge, null), 0);
  });

  test('ranks change exactly at their threshold', () {
    expect(rankFor(0).name, '8 kyu');
    expect(rankFor(49).name, '8 kyu');
    expect(rankFor(50), (name: '7 kyu', from: 50, next: 150));
    expect(rankFor(99999).next, isNull);
  });

  test('daily challenge is stable, open and easy first', () {
    final all = [
      _challenge('hard', Difficulty.hard),
      for (var i = 0; i < 5; i++) _challenge('easy$i', Difficulty.warmUp),
    ];
    final first = dailyChallenge(all, const {}, now)!;
    expect(first.difficulty, Difficulty.warmUp);
    expect(dailyChallenge(all, const {}, now), first);
    Attempt solved(DateTime at) =>
        Attempt(id: first.id, code: '', updatedAt: at, solvedAt: at);
    expect(
      dailyChallenge(all, {first.id: solved(now)}, now),
      first,
      reason: 'solving it today keeps it',
    );
    expect(
      dailyChallenge(all, {first.id: solved(DateTime(2026, 3, 1))}, now),
      isNot(first),
    );
    expect(dailyChallenge(const [], const {}, now), isNull);
  });

  test('streak counts back from today or yesterday', () {
    PracticeDay day(int d) =>
        PracticeDay(id: PracticeDay.idOf(DateTime(2026, 3, d)), points: 2);
    expect(currentStreak([day(9), day(8), day(6)], now), 2);
    expect(currentStreak([day(10), day(9)], now), 2);
    expect(currentStreak([day(8)], now), 0);
  });

  testWidgets('writing a solution passes the tests and earns points', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Remove duplicates'));
    await tester.open(find.text('Run tests'));
    expect(find.text('0 of 4 tests passed'), findsOneWidget);
    await tester.open(find.text('Edit code'));
    await tester.enterText(
      find.byType(TextField),
      'const unique = v => [...new Set(v)];',
    );
    await tester.open(find.text('Run tests'));
    expect(find.text('All 4 tests passed'), findsOneWidget);
    expect(find.text('+20 points'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('a quiz explains the answer and shows the score', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('SQL'));
    await tester.open(find.text('Safety').last);
    await tester.open(find.byKey(const ValueKey('answer')));
    expect(find.text('Correct'), findsOneWidget);
    await tester.open(find.text('Finish'));
    expect(find.text('1/1'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('the playground runs code and keeps a snippet', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Playground'));
    await tester.enterText(
      find.descendant(
        of: find.byType(CodeEditor),
        matching: find.byType(TextField),
      ),
      'console.log(6 * 7)',
    );
    await tester.open(find.text('Run'));
    expect(find.text('42'), findsOneWidget);
    await tester.open(find.byTooltip('Save snippet'));
    await tester.enterText(find.byType(TextFormField), 'Answer');
    await tester.open(find.text('Save'));
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Answer'), findsOneWidget);
    await _finish(tester);
  });
}
