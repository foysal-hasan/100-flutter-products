import 'package:daybook/data/repositories.dart';
import 'package:daybook/domain/diary_entry.dart';
import 'package:daybook/domain/diary_search.dart';
import 'package:daybook/domain/letter.dart';
import 'package:daybook/domain/prompts.dart';
import 'package:daybook/domain/story.dart';
import 'package:daybook/domain/writing_stats.dart';
import 'package:daybook/presentation/cubits/lock_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

DiaryEntry _entry(
  DateTime date, {
  String body = 'one two',
  Mood? mood,
  List<String> tags = const [],
  bool favourite = false,
  String prompt = '',
}) => DiaryEntry(
  id: '$date$body',
  date: date,
  title: 't',
  body: body,
  mood: mood,
  tags: tags,
  favourite: favourite,
  prompt: prompt,
);

void main() {
  final today = DateTime(2026, 5, 4, 21);

  test('word count ignores whitespace and markup', () {
    expect(countWords('  one\n two  three '), 3);
    expect(countWords('- **bold** isn’t > two'), 3);
    expect(countWords(''), 0);
  });

  test('streak and on-this-day follow the calendar', () {
    final entries = [
      _entry(DateTime(2026, 5, 3)),
      _entry(DateTime(2026, 5, 2)),
      _entry(DateTime(2025, 5, 4)),
    ];
    expect(writingStreak(entries, today), 2);
    expect(writingStreak(entries, DateTime(2026, 5, 5)), 0);
    expect(onThisDay(entries, today).single.date.year, 2025);
  });

  test('leap-day entries return on 28 February', () {
    final entries = [_entry(DateTime(2024, 2, 29))];
    expect(onThisDay(entries, DateTime(2026, 2, 28)), hasLength(1));
    expect(onThisDay(entries, DateTime(2028, 2, 28)), isEmpty);
    expect(onThisDay(entries, DateTime(2028, 2, 29)), hasLength(1));
  });

  test('longest streak survives gaps and same-day entries', () {
    expect(
      longestStreak([
        _entry(DateTime(2026, 1, 31)),
        _entry(DateTime(2026, 1, 31, 9)),
        _entry(DateTime(2026, 2)),
        _entry(DateTime(2026, 2, 2)),
        _entry(DateTime(2026, 2, 9)),
      ]),
      3,
    );
    expect(longestStreak([]), 0);
  });

  test('tag influence compares with the average and needs three entries', () {
    final entries = [
      for (var i = 0; i < 3; i++)
        _entry(DateTime(2026, 1, i + 1), mood: Mood.great, tags: ['walk']),
      for (var i = 0; i < 3; i++)
        _entry(DateTime(2026, 2, i + 1), mood: Mood.awful, tags: ['work']),
      _entry(DateTime(2026, 3), mood: Mood.great, tags: ['rare']),
    ];
    final result = moodByTag(entries);
    expect(result.map((r) => r.$1), ['walk', 'work']);
    expect(result.first.$2, greaterThan(0));
    expect(result.last.$2, lessThan(0));
    expect(averageMood([_entry(today)]), isNull);
  });

  test('words by month crosses the year', () {
    final months = wordsByMonth(
      [_entry(DateTime(2025, 12, 31))],
      DateTime(2026, 2, 3),
      months: 3,
    );
    expect(months.map((m) => m.$1.month), [12, 1, 2]);
    expect(months.first.$2, 2);
  });

  group('story markup', () {
    test('reads blocks and inline marks', () {
      final blocks = parseStory('# Title\nplain **bold** and *soft*\n\n- item');
      expect(blocks.map((b) => b.style), [
        StoryStyle.heading,
        StoryStyle.paragraph,
        StoryStyle.bullet,
      ]);
      expect(blocks[1].spans, const [
        StorySpan('plain '),
        StorySpan('bold', bold: true),
        StorySpan(' and '),
        StorySpan('soft', italic: true),
      ]);
    });

    test('keeps unpaired stars', () {
      expect(plainStory('2 * 3 is six'), '2 * 3 is six');
    });

    test('toolbar wraps a selection and toggles line marks', () {
      expect(applyMark('say it', 4, 6, '**'), ('say **it**', 10));
      expect(applyMark('a\nb', 2, 2, '> '), ('a\n> b', 4));
      expect(applyMark('a\n> b', 4, 4, '> '), ('a\nb', 2));
    });
  });

  test('search needs every tag but any of the moods', () {
    final entries = [
      _entry(today, body: 'a', tags: ['x', 'y'], mood: Mood.good),
      _entry(today, body: 'b', tags: ['x'], mood: Mood.low),
      _entry(today, body: 'c', favourite: true),
    ];
    expect(const DiaryQuery(tags: {'x', 'y'}).apply(entries), hasLength(1));
    expect(
      const DiaryQuery(moods: {Mood.good, Mood.low}).apply(entries),
      hasLength(2),
    );
    expect(
      const DiaryQuery(favouritesOnly: true).apply(entries).single.body,
      'c',
    );
  });

  test('excerpt starts near the match', () {
    final entry = _entry(today, body: '${'word ' * 40}needle in the end');
    expect(excerpt(entry, 'needle'), startsWith('…'));
    expect(excerpt(entry, 'needle'), contains('needle'));
    expect(excerpt(entry, ''), startsWith('word'));
  });

  test('tags are normalised', () {
    expect(normaliseTag(' #Long   Walks '), 'long walks');
    expect(normaliseTag(' # '), isNull);
  });

  test('letters open on their day', () {
    final letter = Letter(
      id: 'l',
      title: 't',
      body: 'b',
      writtenAt: DateTime(2026),
      opensOn: DateTime(2026, 5, 5, 18),
    );
    expect(letter.canOpen(today), isFalse);
    expect(letter.daysLeft(today), 1);
    expect(letter.canOpen(DateTime(2026, 5, 5)), isTrue);
    final read = letter.opened(DateTime(2026, 5, 6));
    expect(waitingLetters([letter, read], DateTime(2026, 5, 7)), [letter]);
    expect(read.opened(DateTime(2027)).openedAt, DateTime(2026, 5, 6));
  });

  test('the prompt of a day is stable and can be skipped', () {
    expect(promptFor(today), promptFor(DateTime(2026, 5, 4)));
    expect(promptFor(today, skip: 1), isNot(promptFor(today)));
    expect(
      answersTo('q', [_entry(today, prompt: 'q'), _entry(today)]),
      hasLength(1),
    );
  });

  test('five wrong passcodes block input for a while', () async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final services = await AppServices.create(namespace: 't', seed: const {});
    final lock = LockCubit(PasscodeStore(services))
      ..setCode('1234')
      ..lock();
    for (var i = 0; i < 4; i++) {
      expect(lock.unlock('0000', now: today), 'Wrong passcode');
    }
    expect(lock.unlock('0000', now: today), contains('Too many'));
    expect(lock.unlock('1234', now: today), contains('Too many'));
    expect(
      lock.unlock('1234', now: today.add(const Duration(seconds: 31))),
      isNull,
    );
    await lock.close();
  });

  test('entries survive the JSON mapping', () {
    final entry = _entry(today, mood: Mood.low, tags: ['a'], favourite: true);
    expect(entryFromJson(entryToJson(entry)), entry);
  });
}
