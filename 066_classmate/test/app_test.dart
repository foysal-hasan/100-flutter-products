import 'package:classmate/app.dart';
import 'package:classmate/data/mock_seed.dart';
import 'package:classmate/domain/assignment.dart';
import 'package:classmate/domain/attendance.dart';
import 'package:classmate/domain/course.dart';
import 'package:classmate/domain/exam.dart';
import 'package:classmate/domain/gpa.dart';
import 'package:classmate/domain/gradebook.dart';
import 'package:classmate/domain/inbox.dart';
import 'package:classmate/domain/planner.dart';
import 'package:classmate/domain/planner_settings.dart';
import 'package:classmate/domain/study.dart';
import 'package:classmate/domain/term.dart';
import 'package:classmate/presentation/cubits/focus_cubit.dart';
import 'package:classmate/presentation/widgets/assignment_tile.dart';
import 'support/test_app.dart';

Course _course(
  String id, {
  List<Meeting> meetings = const [
    Meeting(weekday: 1, startMinute: 540, duration: 60),
  ],
}) => Course(
  id: id,
  termId: 't',
  name: id,
  code: id,
  teacher: 'T',
  room: 'R',
  color: 0xFF000000,
  credits: 3,
  meetings: meetings,
  weights: const [GradeWeight('Homework', 40), GradeWeight('Final', 60)],
);

GradeItem _grade(String category, double score, double outOf) => GradeItem(
  id: '$category$score',
  courseId: 'a',
  category: category,
  title: category,
  score: score,
  outOf: outOf,
  date: DateTime(2026, 3, score.round() % 27 + 1),
);

StudySession _studied(DateTime start, [int minutes = 30]) => StudySession(
  id: '$start',
  courseId: 'a',
  title: 'S',
  start: start,
  minutes: minutes,
  isDone: true,
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'classmate',
    seed: mockSeed,
    app: (s) => ClassmateApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'classmate',
    seed: mockSeed,
    app: (s) => ClassmateApp(services: s),
  );

  group('GPA', () {
    test('is weighted by credits and ignores ungraded courses', () {
      expect(
        gpaOf([
          (credits: 3, score: 95),
          (credits: 1, score: 74),
          (credits: 4, score: null),
        ]),
        3.5,
      );
      expect(gpaOf([(credits: 4, score: null)]), isNull);
    });

    test('points needed covers only ungraded credits', () {
      expect(
        pointsNeeded([(credits: 2, score: 84), (credits: 2, score: null)], 3.5),
        4.0,
      );
      expect(pointsNeeded([(credits: 2, score: 84)], 3.5), isNull);
    });

    test('overall GPA weighs terms by credits', () {
      expect(
        cumulativeGpa([(gpa: 3.0, credits: 10), (gpa: 4.0, credits: 30)]),
        3.75,
      );
      expect(cumulativeGpa([]), isNull);
    });
  });

  group('gradebook', () {
    test('normalises over graded components', () {
      final book = Gradebook(_course('a'), [
        _grade('Homework', 8, 10),
        _grade('Homework', 45, 50),
      ]);
      expect(book.averageOf('Homework'), closeTo(88.33, 0.01));
      expect(book.score, closeTo(88.33, 0.01));
      expect(book.openWeight, 60);
    });

    test('works out the mark needed for a target', () {
      final book = Gradebook(_course('a'), [_grade('Homework', 80, 100)]);
      expect(book.neededFor(86), closeTo(90, 1e-9));
      expect(book.neededFor(95)! > 100, isTrue);
      expect(book.projected(90), closeTo(86, 1e-9));
    });

    test('has nothing left to reach once every component is graded', () {
      final book = Gradebook(_course('a'), [
        _grade('Homework', 80, 100),
        _grade('Final', 70, 100),
      ]);
      expect(book.score, closeTo(74, 1e-9));
      expect(book.neededFor(90), isNull);
    });
  });

  group('attendance', () {
    AttendanceSummary summary(int attended, int counted) =>
        AttendanceSummary(attended: attended, counted: counted);

    test('counts late as attended and ignores excused lessons', () {
      AttendanceMark mark(Presence p) => AttendanceMark(
        id: p.name,
        courseId: 'a',
        start: DateTime(2026),
        presence: p,
      );
      expect(AttendanceSummary.of(Presence.values.map(mark)), summary(2, 3));
    });

    test('absences left never drop the rate below the minimum', () {
      expect(summary(17, 20).skippable(80), 1);
      expect(summary(16, 20).skippable(80), 0);
      expect(summary(10, 20).skippable(80), 0);
    });

    test('recovery counts consecutive lessons', () {
      expect(summary(7, 10).recovery(80), 5);
      expect(summary(8, 10).recovery(80), 0);
      expect(summary(9, 10).recovery(100), isNull);
    });
  });

  group('timetable', () {
    test('clash detection allows back-to-back lessons', () {
      final existing = [_course('a')];
      Course other(int start) => _course(
        'b',
        meetings: [Meeting(weekday: 1, startMinute: start, duration: 60)],
      );
      expect(findClash(existing, other(570))?.id, 'a');
      expect(findClash(existing, other(600)), isNull);
      expect(
        hasSelfClash(const [
          Meeting(weekday: 2, startMinute: 540, duration: 60),
          Meeting(weekday: 2, startMinute: 599, duration: 60),
        ]),
        isTrue,
      );
    });

    test('lessons disappear in breaks and outside the term', () {
      final planner = Planner(
        now: DateTime(2026, 3, 2, 8),
        allCourses: [_course('a')],
        terms: [
          Term(
            id: 't',
            name: 'T',
            start: DateTime(2026, 3, 2),
            end: DateTime(2026, 3, 23),
          ),
        ],
        breaks: [
          SchoolBreak(
            id: 'b',
            name: 'B',
            start: DateTime(2026, 3, 9),
            end: DateTime(2026, 3, 13),
          ),
        ],
      );
      expect(planner.lessonsOn(DateTime(2026, 3, 2)), hasLength(1));
      expect(planner.lessonsOn(DateTime(2026, 3, 9)), isEmpty);
      expect(planner.lessonsOn(DateTime(2026, 3, 23)), hasLength(1));
      expect(planner.lessonsOn(DateTime(2026, 3, 30)), isEmpty);
      expect(planner.nextLesson?.date, DateTime(2026, 3, 2));
    });
  });

  test('repeating tasks skip occurrences that already passed', () {
    final task = Assignment(
      id: '1',
      title: 'T',
      courseId: 'a',
      due: DateTime(2026, 3, 2),
      repeatWeeks: 1,
      steps: const [Topic('S', isDone: true)],
    );
    final next = nextOccurrence(task, DateTime(2026, 3, 18, 15), '2')!;
    expect(next.due, DateTime(2026, 3, 23));
    expect(next.steps.single.isDone, isFalse);
    expect(
      nextOccurrence(task.copyWith(repeatWeeks: 0), DateTime(2026, 3, 18), '2'),
      isNull,
    );
  });

  group('revision plan', () {
    Exam exam(DateTime start) => Exam(
      id: 'e',
      courseId: 'a',
      title: 'Final',
      start: start,
      duration: 60,
      room: 'R',
      topics: const [
        Topic('A', isDone: true),
        Topic('B'),
        Topic('C'),
        Topic('D'),
      ],
    );
    final now = DateTime(2026, 3, 1, 12);

    test('spreads open topics and ends with a review', () {
      final plan = planRevision(exam(DateTime(2026, 3, 6, 9)), now);
      expect(plan.map((s) => s.title), ['B', 'C', 'D', 'Full review: Final']);
      expect(plan.map((s) => s.start.day), [2, 3, 4, 5]);
    });

    test('never plans two sessions at once or on the exam day', () {
      final plan = planRevision(exam(DateTime(2026, 3, 3, 9)), now);
      expect(plan.map((s) => s.start).toSet(), hasLength(plan.length));
      expect(plan.every((s) => s.start.day == 2), isTrue);
    });

    test('is empty on the exam day', () {
      expect(planRevision(exam(DateTime(2026, 3, 1, 20)), now), isEmpty);
    });
  });

  group('study time', () {
    test('week start follows the first weekday', () {
      final wednesday = DateTime(2026, 3, 4);
      expect(weekStart(wednesday), DateTime(2026, 3, 2));
      expect(weekStart(wednesday, firstWeekday: 7), DateTime(2026, 3));
      expect(weekStart(DateTime(2026, 3), firstWeekday: 7), DateTime(2026, 3));
    });

    test('streak survives until the day ends', () {
      final now = DateTime(2026, 3, 4, 9);
      final sessions = [
        _studied(DateTime(2026, 3, 3)),
        _studied(DateTime(2026, 3, 2)),
        _studied(DateTime(2026, 2, 28)),
      ];
      expect(studyStreak(sessions, now), 2);
      expect(studyStreak([...sessions, _studied(now)], now), 3);
      expect(studyStreak(const [], now), 0);
    });

    test('focus timer pauses, resumes and stops at the total', () {
      var now = DateTime(2026);
      final cubit = FocusCubit(25, clock: () => now)..start();
      now = now.add(const Duration(minutes: 10));
      cubit.pause();
      now = now.add(const Duration(hours: 1));
      expect(cubit.state.elapsed, const Duration(minutes: 10));
      cubit.start();
      now = now.add(const Duration(minutes: 40));
      cubit.tick();
      expect(cubit.state.stage, FocusStage.finished);
      expect(cubit.state.elapsed, const Duration(minutes: 25));
      cubit.close();
    });
  });

  test('inbox lists overdue work first and respects the reminder window', () {
    final now = DateTime(2026, 3, 1, 12);
    Assignment due(String id, int day) => Assignment(
      id: id,
      title: id,
      courseId: 'a',
      due: DateTime(2026, 3, day),
    );
    final planner = Planner(
      now: now,
      allCourses: [_course('a')],
      assignments: [due('later', 9), due('soon', 3), due('late', -1)],
    );
    final notices = buildNotices(planner, const PlannerSettings());
    expect(notices.map((n) => n.targetId), ['late', 'soon']);
    expect(notices.first.kind, NoticeKind.overdue);
  });

  testWidgets('completing a task and undoing a delete', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    expect(find.text('To do 13'), findsOneWidget);
    await tester.open(find.text('Read chapters 7 and 8'));
    await tester.open(find.text('Mark as done'));
    expect(find.text('Reopen task'), findsOneWidget);
    await tester.open(find.byTooltip('Delete task'));
    await tester.drag(find.byType(AssignmentTile).first, const Offset(0, 600));
    await settle(tester);
    expect(find.text('Completed 6'), findsOneWidget);
    await tester.open(find.text('Undo'));
    expect(find.text('Completed 7'), findsOneWidget);
    expect(find.text('To do 12'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('a new mark changes the course grade', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Modern History'));
    expect(find.text('--'), findsOneWidget);
    await tester.open(find.text('Mark'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Treaty notes');
    await tester.enterText(find.byType(TextFormField).at(1), '18');
    await tester.enterText(find.byType(TextFormField).at(2), '20');
    await tester.open(find.text('Save mark'));
    expect(find.text('90.0%'), findsOneWidget);
    expect(find.text('A-'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('a clashing lesson blocks saving the course', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Course'));
    for (final (i, text) in [
      'Chemistry',
      'CHEM 1',
      'Lab 9',
      'Dr. Voss',
    ].indexed) {
      await tester.enterText(find.byType(TextFormField).at(i), text);
    }
    await tester.open(find.text('Save course'));
    expect(find.text('Add at least one weekly lesson.'), findsOneWidget);
    await tester.open(find.text('Add lesson'));
    await tester.open(find.text('Save lesson'));
    await tester.open(find.text('Save course'));
    expect(find.text('A lesson clashes with Calculus II.'), findsOneWidget);
    await _finish(tester);
  });
}
