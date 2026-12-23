import 'package:moodlight/app.dart';
import 'package:moodlight/data/mock_seed.dart';
import 'package:moodlight/domain/activity.dart';
import 'package:moodlight/domain/calm.dart';
import 'package:moodlight/domain/entry_query.dart';
import 'package:moodlight/domain/moments.dart';
import 'package:moodlight/domain/mood_entry.dart';
import 'package:moodlight/domain/mood_stats.dart';
import 'package:moodlight/domain/reflection.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'moodlight',
    seed: mockSeed,
    app: (s) => MoodlightApp(services: s),
  );

  MoodEntry entry(
    int day,
    Mood mood, {
    int hour = 20,
    List<String> activities = const [],
    List<String> emotions = const [],
    String note = '',
    double? sleep,
    bool favorite = false,
    int month = 5,
  }) => MoodEntry(
    id: '$month-$day-$hour',
    at: DateTime(2026, month, day, hour),
    mood: mood,
    activities: activities,
    emotions: emotions,
    note: note,
    sleepHours: sleep,
    isFavorite: favorite,
  );

  group('streak', () {
    test('survives an open today, ignores double entries, stops at gaps', () {
      final entries = [
        entry(1, Mood.okay),
        entry(3, Mood.good),
        entry(3, Mood.low, hour: 9),
        entry(4, Mood.low),
      ];
      expect(checkInStreak(entries, DateTime(2026, 5, 5)), 2);
      expect(checkInStreak(entries, DateTime(2026, 5, 4)), 2);
      expect(checkInStreak(entries, DateTime(2026, 5, 7)), 0);
    });
  });

  group('activity effects', () {
    test('compare day averages with and without', () {
      final entries = [
        for (final day in [1, 2, 3])
          entry(day, Mood.great, activities: ['run']),
        for (final day in [4, 5, 6]) entry(day, Mood.low),
        entry(1, Mood.good, hour: 9),
      ];
      final effect = activityEffects(entries).single;
      expect(effect.days, 3);
      expect(effect.withIt, closeTo((4.5 + 5 + 5) / 3, 1e-9));
      expect(effect.withoutIt, 2);
    });

    test('need three days on each side', () {
      final entries = [
        for (final day in [1, 2, 3])
          entry(day, Mood.great, activities: ['run']),
        entry(4, Mood.low),
      ];
      expect(activityEffects(entries), isEmpty);
    });
  });

  test('sleep bands use their limits and need three entries', () {
    expect(SleepBand.of(5.5), SleepBand.short);
    expect(SleepBand.of(6), SleepBand.medium);
    expect(SleepBand.of(8), SleepBand.long);
    final entries = [
      for (final day in [1, 2, 3]) entry(day, Mood.low, sleep: 5),
      entry(4, Mood.great, sleep: 9),
    ];
    expect(moodBySleep(entries), {SleepBand.short: 2.0});
  });

  group('goals', () {
    final goal = Goal(
      id: 'g',
      activityId: 'run',
      perWeek: 2,
      createdAt: DateTime(2026),
    );
    // 4 May 2026 is a Monday.
    final entries = [
      entry(4, Mood.good, activities: ['run']),
      entry(4, Mood.good, hour: 8, activities: ['run']),
      entry(10, Mood.good, activities: ['run']),
      entry(11, Mood.good, activities: ['run']),
      entry(12, Mood.good, activities: ['run']),
      entry(18, Mood.good, activities: ['run']),
    ];

    test('count days, not check-ins, from Monday to Sunday', () {
      expect(goalDays(goal, entries, DateTime(2026, 5, 7)), 2);
      expect(goalDays(goal, entries, DateTime(2026, 5, 17)), 2);
    });

    test('an unfinished week does not break the streak', () {
      expect(goalStreak(goal, entries, DateTime(2026, 5, 18, 12)), 2);
      expect(goalStreak(goal, entries, DateTime(2026, 5, 26)), 0);
    });
  });

  test('query combines text, moods and flags', () {
    final entries = [
      entry(1, Mood.good, note: 'Lake swim', emotions: ['Calm']),
      entry(2, Mood.low, note: 'Rain'),
      entry(3, Mood.good, favorite: true),
    ];
    List<int> days(EntryQuery q) =>
        q.apply(entries).map((e) => e.at.day).toList();
    expect(days(const EntryQuery()), [3, 2, 1]);
    expect(days(const EntryQuery(text: 'calm')), [1]);
    expect(days(const EntryQuery(moods: {Mood.good}, onlyNotes: true)), [1]);
    expect(days(const EntryQuery(onlyFavorites: true)), [3]);
    expect(days(const EntryQuery(oldestFirst: true)), [1, 2, 3]);
  });

  test('csv quotes text and neutralises formulas', () {
    final csv = entriesToCsv(
      [
        entry(1, Mood.good, note: '=SUM(1), "hi"', activities: ['x', 'gone']),
      ],
      const [
        Activity(id: 'x', name: 'Run', icon: 'run', group: ActivityGroup.body),
      ],
    );
    expect(csv, contains('Run; Deleted'));
    expect(csv, contains('"\'=SUM(1), ""hi"""'));
  });

  group('breathing', () {
    test('steps follow the clock across rounds', () {
      const box = BreathPattern.box;
      expect(box.at(0), (
        step: BreathStep.inhale,
        left: 4,
        length: 4,
        round: 1,
      ));
      expect(box.at(7).step, BreathStep.hold);
      expect(box.at(15).left, 1);
      expect(box.at(16).round, 2);
      expect(box.roundsFor(1), 4);
      expect(BreathPattern.even.roundsFor(1), 6);
    });

    test('average lift ignores unanswered sessions', () {
      CalmSession session(Mood before, Mood? after) => CalmSession(
        id: '$before',
        pattern: BreathPattern.box,
        seconds: 60,
        at: DateTime(2026),
        before: before,
        after: after,
      );
      expect(averageLift([session(Mood.good, null)]), isNull);
      expect(
        averageLift([
          session(Mood.low, Mood.good),
          session(Mood.okay, Mood.okay),
          session(Mood.great, null),
        ]),
        1,
      );
    });
  });

  group('moments', () {
    test('a hard stretch needs three low days in a row', () {
      final now = DateTime(2026, 5, 10);
      final low = [
        entry(7, Mood.low),
        entry(8, Mood.awful),
        entry(9, Mood.low),
      ];
      expect(hasHardStretch(low, now), isTrue);
      expect(hasHardStretch([...low, entry(10, Mood.good)], now), isFalse);
      expect(hasHardStretch(low.take(2), now), isFalse);
    });

    test('memories are old, bright and written', () {
      final now = DateTime(2026, 5, 20);
      final same = entry(20, Mood.great, month: 3, note: 'Sea');
      expect(
        memoryFor([same, entry(19, Mood.great, note: 'Yesterday')], now),
        same,
      );
      expect(memoryFor([entry(20, Mood.great, month: 3)], now), isNull);
    });
  });

  test('the prompt changes daily and stays put within a day', () {
    final morning = DateTime(2026, 5, 20, 7);
    expect(promptFor(morning), promptFor(DateTime(2026, 5, 20, 23)));
    expect(promptFor(morning), isNot(promptFor(DateTime(2026, 5, 21))));
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'moodlight',
    seed: mockSeed,
    app: (s) => MoodlightApp(services: s),
  );

  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('checks in with a mood, word and activity', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Great').first);
    await settle(tester);
    await tester.open(find.text('Joyful').last);
    await tester.open(find.text('Music').last);
    await tester.tap(find.text('Save check-in'));
    await settle(tester);
    expect(find.text('Feeling great'), findsOneWidget);
    final saved = tester
        .element(find.text('Feeling great'))
        .read<CollectionCubit<MoodEntry>>()
        .items
        .first;
    expect(saved.emotions, ['Joyful']);
    expect(saved.activities, ['music']);
    await shutDown(tester);
  });

  testWidgets('a PIN is confirmed, then guards the app', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await launch(tester);
    Future<void> type(String pin) async {
      for (final digit in pin.split('')) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await settle(tester);
    }

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.open(find.text('Lock with a PIN'));
    await type('4711');
    await type('4712');
    expect(find.text('The PINs differ, try again'), findsOneWidget);
    await type('4711');
    expect(find.text('Settings'), findsOneWidget);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(find.text('Enter your PIN to open the journal.'), findsOneWidget);
    await type('0000');
    expect(find.text('That PIN is not right'), findsOneWidget);
    await type('4711');
    expect(find.text('Today'), findsWidgets);
    await shutDown(tester);
  });
}
