import 'dart:math';

import 'package:wordsmith/app.dart';
import 'package:wordsmith/data/mock_seed.dart';
import 'package:wordsmith/data/seed_words_a.dart';
import 'package:wordsmith/data/seed_words_b.dart';
import 'package:wordsmith/domain/progress.dart';
import 'package:wordsmith/domain/quiz.dart';
import 'package:wordsmith/domain/review.dart';
import 'package:wordsmith/domain/sentence.dart';
import 'package:wordsmith/domain/word.dart';

import 'support/test_app.dart';

Word _word(
  String term, {
  String definition = 'x',
  String example = '',
  List<String> synonyms = const [],
}) => Word(
  id: term,
  term: term,
  phonetic: '',
  partOfSpeech: 'noun',
  definition: definition,
  example: example,
  synonyms: synonyms,
  origin: '',
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'wordsmith',
    seed: mockSeed,
    app: (s) => WordsmithApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'wordsmith',
    seed: mockSeed,
    app: (s) => WordsmithApp(services: s),
  );

  final words = [for (final t in 'abcdef'.split('')) _word(t)];
  final now = DateTime(2026, 5, 10, 9);

  test('word of the day is stable, and every word comes round once', () {
    final morning = wordOfTheDay(words, DateTime(2026, 5, 1, 7));
    expect(wordOfTheDay(words, DateTime(2026, 5, 1, 23)), morning);
    final cycle = {
      for (var i = 0; i < words.length; i++)
        wordOfTheDay(words, DateTime(2026, 5, 1 + i)),
    };
    expect(cycle, hasLength(words.length));
  });

  test('search ranks term matches above synonyms and definitions', () {
    final found = searchWords([
      _word('zeta', definition: 'like glow'),
      _word('beam', synonyms: ['glow']),
      _word('Glower'),
      _word('other'),
    ], 'glow');
    expect(found.map((w) => w.term), ['Glower', 'beam', 'zeta']);
  });

  test('uses of a word are found with endings but not inside other words', () {
    String? used(String text, String term) {
      final use = findUse(text, term);
      return use == null ? null : text.substring(use.start, use.end);
    }

    expect(used('They obfuscated it.', 'Obfuscate'), 'obfuscated');
    expect(used('Two maladies at once', 'Malady'), 'maladies');
    expect(used('a cat sat', 'Lucid'), isNull);
    expect(used('The pellucid lake', 'Lucid'), isNull);
  });

  test('every dictionary example uses its word, so gap quizzes work', () {
    for (final w in [...seedWordsA, ...seedWordsB]) {
      expect(
        findUse(w['example'] as String, w['term'] as String),
        isNotNull,
        reason: '${w['term']}',
      );
    }
  });

  group('spaced repetition', () {
    test('better ratings never wait less', () {
      for (final days in [0, 1, 2, 7, 30]) {
        final review = Review(
          id: 'a',
          due: now,
          firstSeen: now,
          intervalDays: days,
          ease: 1.3,
        );
        final waits = [for (final r in Rating.values) nextInterval(review, r)];
        expect(waits, [...waits]..sort());
        expect(waits.toSet(), hasLength(4), reason: '$days');
      }
    });

    test('forgetting resets the interval, lowers ease and counts a lapse', () {
      var review = schedule(null, 'a', Rating.good, now);
      expect(review.intervalDays, 2);
      expect(review.due, DateTime(2026, 5, 12));
      review = schedule(review, 'a', Rating.again, now);
      expect(review.intervalDays, 0);
      expect(review.isDue(now), isTrue);
      expect(review.lapses, 1);
      expect(review.ease, closeTo(2.3, 1e-9));
      for (var i = 0; i < 20; i++) {
        review = schedule(review, 'a', Rating.again, now);
      }
      expect(review.ease, Review.minimumEase);
    });

    test('queue holds overdue words, then new ones within the limit', () {
      Review due(String id, int day, {DateTime? first}) => Review(
        id: id,
        due: DateTime(2026, 5, day),
        firstSeen: first ?? DateTime(2026, 4),
        intervalDays: 3,
      );
      final reviews = {
        'a': due('a', 10),
        'b': due('b', 8),
        'c': due('c', 11, first: now),
      };
      final queue = studyQueue(words, reviews, now, newPerDay: 2);
      expect(queue.map((w) => w.id), ['b', 'a', 'd']);
      expect(forecast(reviews.values, now, days: 3), [2, 1, 0]);
    });
  });

  group('quiz', () {
    test('has four unique options including the answer', () {
      for (final q in buildQuiz(words.take(2).toList(), words, Random(1))) {
        expect(q.options.toSet().length, 4);
        expect(q.options, contains(q.word));
      }
    });

    test('never offers a second correct synonym', () {
      final pool = [
        _word('calm', synonyms: ['quiet']),
        _word('still', synonyms: ['quiet']),
        ...words,
      ];
      final quiz = buildQuiz(
        [pool.first],
        pool,
        Random(3),
        mode: QuizMode.synonym,
      );
      expect(quiz.single.options.map((w) => w.term), isNot(contains('still')));
    });

    test('gap questions hide the word and skip unusable examples', () {
      final quiz = buildQuiz(
        [_word('lucid', example: 'A lucid plan.'), _word('sonder')],
        words,
        Random(1),
        mode: QuizMode.gap,
      );
      expect(quiz.single.prompt, 'A _______ plan.');
    });

    test('spelling allows a single slip', () {
      expect(checkSpelling(' Lucid ', 'lucid'), Spelling.exact);
      expect(checkSpelling('lucad', 'Lucid'), Spelling.close);
      expect(checkSpelling('luciid', 'Lucid'), Spelling.close);
      expect(checkSpelling('lucia d', 'Lucid'), Spelling.wrong);
    });
  });

  test('streaks survive an unfinished today and find the longest run', () {
    StudyDay day(int d, [int answers = 5]) => StudyDay(
      id: StudyDay.idOf(DateTime(2026, 5, d)),
      answers: answers,
      correct: 4,
    );
    final days = [day(9), day(8), day(5), day(4), day(3), day(2), day(1, 0)];
    expect(currentStreak(days, now), 2);
    expect(longestStreak(days), 4);
    expect(accuracy(days, now, window: 3), 0.8);
    expect(accuracy(const [], now), isNull);
  });

  test('sentences need the word and some context', () {
    final word = _word('Lucid');
    expect(checkSentence('Lucid.', word), contains('four words'));
    expect(checkSentence('This has nothing in it.', word), contains('lucid'));
    expect(checkSentence('He gave a lucid answer.', word), isNull);
  });

  testWidgets('a quiz answer reveals the explanation', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Meanings'));
    await tester.open(find.text('Start with 10 questions'));
    expect(find.text('1 of 10'), findsOneWidget);
    await tester.open(find.byType(AppCard));
    await tester.open(find.text('Continue'));
    expect(find.text('2 of 10'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('rating a card can be undone', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.textContaining('cards to review'));
    final before = tester
        .widgetList<Text>(find.textContaining(' left'))
        .first
        .data!;
    await tester.open(find.text('Show meaning'));
    await tester.open(find.text('Easy'));
    expect(find.text(before), findsNothing);
    await tester.open(find.byTooltip('Undo last rating'));
    expect(find.text(before), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('an own word is validated, saved and searchable', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.byTooltip('Add your own word'));
    await tester.enterText(find.byType(TextFormField).at(0), 'lucid');
    await tester.enterText(find.byType(TextFormField).at(1), 'A small creek');
    await tester.open(find.text('Save entry'));
    await tester.drag(find.byType(ListView).last, const Offset(0, 900));
    await settle(tester);
    expect(find.text('This word is already in the dictionary'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'rivulet');
    await tester.open(find.text('Save entry'));
    await tester.enterText(find.byType(TextField).first, 'creek');
    await settle(tester);
    expect(find.text('Rivulet'), findsOneWidget);
    await _finish(tester);
  });
}
