import 'package:pageturner/app.dart';
import 'package:pageturner/data/glossary.dart';
import 'package:pageturner/data/mappers.dart';
import 'package:pageturner/data/mock_seed.dart';
import 'package:pageturner/domain/annotations.dart';
import 'package:pageturner/domain/book.dart';
import 'package:pageturner/domain/habit.dart';
import 'package:pageturner/domain/progress.dart';
import 'package:pageturner/domain/text_tools.dart';
import 'package:pageturner/domain/vocabulary.dart';
import 'package:pageturner/presentation/reader/page_view_text.dart';
import 'package:pageturner/presentation/reader/paginator.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'pageturner',
    seed: mockSeed,
    app: (s) => PageturnerApp(services: s),
  );

  final books = mockSeed['books']!.map(bookFromJson).toList();
  final now = DateTime(2026, 3, 30, 20);

  group('progress', () {
    final book = books.first;

    test('jumping back never lowers the furthest point', () {
      final read = const ReadingProgress(
        id: 'b0',
      ).movedTo(const Locator(2, 40), now).movedTo(const Locator(0, 5), now);
      expect(read.position, const Locator(0, 5));
      expect(read.furthest, const Locator(2, 40));
      expect(read.status, ReadingStatus.reading);
      expect(
        read.fraction(book),
        closeTo(book.fractionAt(read.furthest), 1e-9),
      );
    });

    test('finishing keeps the first date, restarting clears everything', () {
      final later = now.add(const Duration(days: 9));
      final done = const ReadingProgress(
        id: 'b0',
      ).finished(book, now).movedTo(Locator.start, later).finished(book, later);
      expect(done.finishedAt, now);
      expect(done.fraction(book), 1);
      expect(done.restarted().status, ReadingStatus.unread);
    });

    test('fractions run from zero to one and words add up', () {
      expect(book.fractionAt(Locator.start), 0);
      expect(book.fractionAt(book.end), 1);
      expect(book.wordsAfter(Locator.start), book.words);
      expect(book.wordsAfter(book.end), 0);
    });
  });

  group('habit', () {
    ReadingDay day(int daysAgo, int minutes, {int wpm = 200}) => ReadingDay(
      date: DateTime(now.year, now.month, now.day - daysAgo),
      seconds: minutes * 60,
      words: minutes * wpm,
    );

    test('streak survives an unfinished today but not a missed day', () {
      final days = [day(0, 3), day(1, 20), day(2, 25), day(4, 40)];
      expect(readingStreak(days, 20, now), 2);
      expect(readingStreak([day(0, 20), ...days.skip(1)], 20, now), 3);
      expect(readingStreak(const [], 20, now), 0);
      expect(longestStreak(days, 20), 2);
      expect(longestStreak(const [], 20), 0);
    });

    test('idle time is capped and flipped pages earn nothing', () {
      expect(PageCredit.of(const Duration(minutes: 1), 200).seconds, 60);
      expect(PageCredit.of(const Duration(hours: 1), 120).seconds, 120);
      expect(PageCredit.of(const Duration(seconds: 2), 200), PageCredit.none);
      expect(PageCredit.of(const Duration(minutes: 5), 0), PageCredit.none);
    });

    test('speed is measured, limited and has a default', () {
      expect(readingSpeed(const []), 220);
      expect(readingSpeed([day(0, 30, wpm: 180)]), 180);
      expect(readingSpeed([day(0, 30, wpm: 5000)]), 600);
      expect(minutesFor(0, 200), 0);
      expect(minutesFor(201, 200), 2);
    });
  });

  group('text', () {
    const text =
        'He knocked. "Come in," said Mrs. Aldous. "Mind the pike!" He did.\n\n'
        'Nobody else came';
    String sentence(String word) {
      final (start, end) = sentenceAt(text, text.indexOf(word) + 1);
      return text.substring(start, end);
    }

    test('sentences respect quotes, titles and paragraphs', () {
      expect(sentence('knocked'), 'He knocked.');
      expect(sentence('Come'), '"Come in," said Mrs. Aldous.');
      expect(sentence('Aldous'), '"Come in," said Mrs. Aldous.');
      expect(sentence('pike'), '"Mind the pike!"');
      expect(sentence('did'), 'He did.');
      expect(sentence('Nobody'), 'Nobody else came');
      expect(sentenceAt('', 0), (0, 0));
    });

    test('words are trimmed and looked up with simple endings', () {
      expect(wordAt("The sea's edge", 5), 'sea');
      expect(wordAt('a b', 1), '');
      expect(defineWord('lanterns', glossary), glossary['lantern']);
      expect(defineWord('Ledger', glossary), isNotNull);
      expect(defineWord('zzz', glossary), isNull);
    });

    test('search returns ordered hits with context', () {
      final hits = searchBook(books.first, 'LEDGER');
      expect(hits, isNotEmpty);
      expect(hits.first.match.toLowerCase(), 'ledger');
      for (var i = 1; i < hits.length; i++) {
        expect(hits[i].at > hits[i - 1].at, isTrue);
      }
      expect(searchBook(books.first, 'a'), isEmpty);
    });
  });

  test('known words move up a box, forgotten ones start again', () {
    final word = Word(
      id: 'quay',
      meaning: '',
      bookId: 'b0',
      sentence: '',
      box: 2,
      dueOn: now,
      addedAt: now,
    );
    final known = word.reviewed(knewIt: true, now: now);
    expect((known.box, known.dueOn), (3, DateTime(2026, 4, 3)));
    expect(known.isDue(now), isFalse);
    final forgotten = word.reviewed(knewIt: false, now: now);
    expect(forgotten.box, 1);
    expect(forgotten.isDue(now), isTrue);
    expect(dueWords([known, word, forgotten], now), [forgotten, word]);
    expect(
      known
          .reviewed(knewIt: true, now: now)
          .reviewed(knewIt: true, now: now)
          .reviewed(knewIt: true, now: now)
          .box,
      5,
    );
  });

  test('seeded highlights quote real sentences and export as Markdown', () {
    final highlights = mockSeed['highlights']!.map(highlightFromJson).toList();
    final markdown = highlightsToMarkdown(highlights, books);
    expect(markdown, contains('> Most mending, her grandmother said'));
    expect(markdown, contains('Read this at the wedding.'));
    expect(markdown.indexOf('The Tidekeeper'), lessThan(markdown.length));
  });

  testWidgets('pagination loses no text and keeps places across font sizes', (
    tester,
  ) async {
    const size = Size(320, 560);
    for (final book in books) {
      for (final fontSize in [14.0, 30.0]) {
        final pages = paginate(
          book,
          size: size,
          style: TextStyle(fontSize: fontSize, height: 1.6),
        );
        for (final (c, chapter) in book.chapters.indexed) {
          final own = pages.where((p) => p.chapter == c).toList();
          expect(own.first.start, 0);
          expect(own.last.end, chapter.text.length);
          for (var i = 1; i < own.length; i++) {
            final skipped = chapter.text.substring(
              own[i - 1].end,
              own[i].start,
            );
            expect(skipped.trim(), isEmpty);
          }
        }
        const place = Locator(1, 200);
        final page = pages[pageOf(pages, place)];
        expect(page.chapter, 1);
        expect(page.start <= 200 && 200 < page.end, isTrue);
      }
    }
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'pageturner',
      seed: mockSeed,
      app: (s) => PageturnerApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('turning a page advances and bookmarks it', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    final before = tester
        .widget<Text>(find.textContaining(RegExp('^Page ')))
        .data;
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await settle(tester);
    final after = tester
        .widget<Text>(find.textContaining(RegExp('^Page ')))
        .data;
    expect(after, isNot(before));
    await tester.tap(find.byTooltip('Bookmark page'));
    await settle(tester);
    expect(find.byTooltip('Remove bookmark'), findsWidgets);
    await close(tester);
  });

  testWidgets('holding a sentence highlights it', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    final page = tester.getRect(find.byType(PageText).first);
    await tester.longPressAt(page.topLeft + const Offset(90, 40));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Remember this');
    await tester.tap(find.text('Highlight'));
    await settle(tester);
    await tester.tap(find.byTooltip('Close book'));
    await settle(tester);
    await tester.tab(3);
    expect(find.text('Remember this'), findsOneWidget);
    await close(tester);
  });

  testWidgets('practice repeats forgotten words until they are known', (
    tester,
  ) async {
    await launch(tester);
    await tester.tab(3);
    await tester.tap(find.text('Words'));
    await settle(tester);
    await tester.tap(find.text('Practise 3 words'));
    await settle(tester);
    for (final answer in ['Forgot', 'Knew it', 'Knew it', 'Knew it']) {
      await tester.tap(find.text('Show meaning'));
      await settle(tester);
      await tester.tap(find.text(answer));
      await settle(tester);
    }
    expect(find.text('2 of 3 known at once.'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(find.text('Nothing due today'), findsOneWidget);
    await close(tester);
  });
}
