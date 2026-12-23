import 'package:calmspace/app.dart';
import 'package:calmspace/data/mock_seed.dart';
import 'package:calmspace/domain/breathing.dart';
import 'package:calmspace/domain/course.dart';
import 'package:calmspace/domain/letters.dart';
import 'package:calmspace/domain/meditation.dart';
import 'package:calmspace/domain/practice.dart';
import 'package:calmspace/domain/wellbeing.dart';
import 'package:calmspace/presentation/cubits/practice_cubit.dart';

import 'support/test_app.dart';

final _today = DateTime(2026, 5, 20, 12);

Sitting _sit(
  int day, {
  int minutes = 5,
  String title = 'A',
  String? course,
  int? lesson,
  int? before,
  int? after,
}) => Sitting(
  id: '$day-$title-$lesson',
  title: title,
  date: DateTime(2026, 5, day, 9),
  minutes: minutes,
  courseId: course,
  lesson: lesson,
  before: before,
  after: after,
);

Meditation _session(
  String id, {
  int minutes = 8,
  Topic topic = Topic.basics,
  bool favorite = false,
}) => Meditation(
  id: id,
  title: id,
  guide: 'G',
  minutes: minutes,
  moods: const [Mood.tired],
  color: 0,
  steps: const ['one', 'two'],
  topic: topic,
  isFavorite: favorite,
);

Future<void> _pump(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'calmspace',
  seed: mockSeed,
  app: (s) => CalmspaceApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'calmspace',
    seed: mockSeed,
    app: (s) => CalmspaceApp(services: s),
  );

  group('breathing', () {
    test('skips zero-length phases and loops', () {
      expect(BreathPattern.coherent.at(5), (BreathPhase.exhale, 5));
      expect(BreathPattern.relax.at(4), (BreathPhase.hold, 7));
      expect(BreathPattern.box.at(16), (BreathPhase.inhale, 4));
    });

    test('custom rhythms need a name and real breaths', () {
      expect(BreathPattern.problem(' ', const [4, 0, 4, 0]), isNotNull);
      expect(BreathPattern.problem('A', const [1, 0, 4, 0]), isNotNull);
      expect(BreathPattern.problem('A', const [4, 0, 1, 0]), isNotNull);
      expect(BreathPattern.problem('A', const [4, 0, 4, 0]), isNull);
    });

    test('timer pulses at intervals but not at the start or end', () {
      const timer = TimerPreset(id: 't', name: 'T', minutes: 10, interval: 5);
      expect(timer.pulsesAt(0), isFalse);
      expect(timer.pulsesAt(300), isTrue);
      expect(timer.pulsesAt(600), isFalse);
    });
  });

  group('practice', () {
    test('minutes are grouped by day', () {
      final week = minutesByDay([
        _sit(20),
        _sit(20, minutes: 7, title: 'B'),
      ], _today);
      expect(week.length, 7);
      expect(week.last.$2, 12);
    });

    test('grace forgives one missed day per seven practised', () {
      final sittings = [
        for (final day in [19, 18, 16, 15, 13]) _sit(day),
      ];
      expect(practiceStreak(sittings, _today, grace: false), 2);
      expect(practiceStreak(sittings, _today), 4);
      expect(practiceStreak([_sit(17)], _today), 0);
    });
  });

  group('course', () {
    const lesson = Lesson(title: 'L', minutes: 5, steps: []);
    const course = Course(
      id: 'c',
      title: 'C',
      summary: '',
      guide: 'G',
      color: 0,
      lessons: [lesson, lesson, lesson],
    );
    CourseProgress progress(List<Sitting> sittings) =>
        CourseProgress(course, sittings, _today);

    test('the next lesson opens the day after the previous one', () {
      final fresh = progress([]);
      expect(fresh.status(0), LessonStatus.open);
      expect(fresh.status(1), LessonStatus.locked);
      final yesterday = progress([_sit(19, course: 'c', lesson: 0)]);
      expect(yesterday.status(1), LessonStatus.open);
      final sameDay = progress([_sit(20, course: 'c', lesson: 0)]);
      expect(sameDay.status(1), LessonStatus.tomorrow);
    });

    test('repeating a lesson does not lock the next one again', () {
      final repeated = progress([
        _sit(18, course: 'c', lesson: 0),
        _sit(20, course: 'c', lesson: 0),
      ]);
      expect(repeated.status(1), LessonStatus.open);
      expect(repeated.completed, 1);
      expect(repeated.next, 1);
    });

    test('an open lesson arrives as a letter', () {
      final letters = buildLetters(
        sittings: [_sit(19, course: 'c', lesson: 0)],
        courses: const [course],
        now: _today,
        goalMinutes: 10,
      );
      expect(
        letters.where((l) => l.kind == LetterKind.lesson).single.courseId,
        'c',
      );
    });
  });

  group('suggestions', () {
    test('need at least two ratings to say what helps', () {
      final sittings = [
        _sit(1, before: 1, after: 3),
        _sit(2, before: 2, after: 3),
        _sit(3, title: 'B', before: 1, after: 5),
      ];
      final helps = whatHelps(sittings);
      expect(helps.single.title, 'A');
      expect(helps.single.average, 1.5);
    });

    test('prefer sleep sessions at night and avoid repeats', () {
      List<String> order(DateTime now, [List<Sitting> sittings = const []]) => [
        for (final s in suggest(
          sessions: [
            _session('day'),
            _session('night', minutes: 20, topic: Topic.sleep),
          ],
          sittings: sittings,
          mood: Mood.tired,
          now: now,
          preferredMinutes: 8,
        ))
          s.session.id,
      ];
      expect(order(_today).first, 'day');
      expect(order(DateTime(2026, 5, 20, 22)).first, 'night');
      expect(order(_today, [_sit(20, title: 'day')]).first, 'night');
    });

    test('filters combine and favourites narrow further', () {
      final all = [
        _session('a', minutes: 4, favorite: true),
        _session('b', minutes: 9),
      ];
      const short = SessionFilter(length: LengthFilter.short);
      expect(short.apply(all).single.id, 'a');
      expect(const SessionFilter(favorites: true).apply(all).length, 1);
      expect(short.copyWith(topic: () => Topic.sleep).apply(all), isEmpty);
    });
  });

  test('practice clock catches up after time in the background', () async {
    final cubit = PracticeCubit(60, autoStart: true)
      ..catchUp(const Duration(seconds: 20));
    expect(cubit.state.elapsed, 20);
    cubit.pause();
    cubit.catchUp(const Duration(seconds: 20));
    expect(cubit.state.elapsed, 20);
    cubit.start();
    cubit.catchUp(const Duration(minutes: 5));
    expect(cubit.isDone, isTrue);
    expect(cubit.state.running, isFalse);
    await cubit.close();
  });

  testWidgets('a practised session is saved with its reflection', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Explore'));
    await settle(tester);
    await tester.open(find.text('Quiet the Storm'));
    await tester.tap(find.text('Begin'));
    await settle(tester);
    for (var i = 0; i < 61; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.open(find.text('Finish and save'));
    expect(find.text('Well sat'), findsOneWidget);
    await tester.open(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Rain on the roof');
    await tester.open(find.text('Done'));
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Journey'));
    await settle(tester);
    await tester.open(find.text('Journal'));
    expect(find.text('Rain on the roof'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('filters can be cleared when nothing matches', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Explore'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await settle(tester);
    expect(find.text('Nothing matches'), findsOneWidget);
    await tester.open(find.text('Clear filters').last);
    expect(find.text('Courses'), findsOneWidget);
    await _close(tester);
  });
}
