import 'package:courseway/app.dart';
import 'package:courseway/data/course_text.dart';
import 'package:courseway/data/mappers.dart';
import 'package:courseway/data/mock_seed.dart';
import 'package:courseway/domain/catalogue.dart';
import 'package:courseway/domain/community.dart';
import 'package:courseway/domain/course.dart';
import 'package:courseway/domain/enrolment.dart';
import 'package:courseway/domain/note.dart';
import 'package:courseway/domain/notice.dart';
import 'package:courseway/domain/study_log.dart';
import 'package:courseway/domain/study_plan.dart';
import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'courseway',
    seed: mockSeed,
    app: (s) => CoursewayApp(services: s),
  );

  // A Wednesday.
  final now = DateTime(2026, 3, 11, 15);
  final courses = mockSeed['courses']!.map(courseFromJson).toList();
  final python = courses[1];

  Enrolment enrolment(Course course, {int lessons = 0, bool focus = false}) =>
      Enrolment(
        id: course.id,
        enrolledAt: now,
        isFocus: focus,
        completed: {for (final l in course.lessons.take(lessons)) l.id: now},
      );

  group('course content', () {
    test('every lesson has text, a check and a realistic length', () {
      expect(courses, hasLength(8));
      for (final course in courses) {
        expect(course.lessons.length, inInclusiveRange(3, 4));
        expect(course.quiz, hasLength(4), reason: course.title);
        expect(course.project.rubric, hasLength(3));
        for (final lesson in course.lessons) {
          expect(lesson.blocks.length, greaterThanOrEqualTo(3));
          expect(lesson.minutes, inInclusiveRange(3, 12));
        }
        for (final item in [
          ...course.quiz,
          for (final l in course.lessons) l.check,
        ]) {
          expect(item.options.toSet(), hasLength(3), reason: item.question);
          expect(item.why, isNotEmpty);
        }
      }
    });

    test('the parser keeps code indentation and rejects typos', () {
      final parsed = parseCourse(
        'x',
        '# One | 5\ncode: for a in b:\ncode:     go(a)\n? Q | r | a | b | why',
      );
      final blocks = parsed.lessons.single['blocks'] as List<Json>;
      expect(blocks.last['text'], '    go(a)');
      expect((parsed.lessons.single['check'] as Json)['options'], [
        'a',
        'r',
        'b',
      ]);
      expect(
        () => parseCourse('x', '# A | 1\npp: text'),
        throwsFormatException,
      );
    });
  });

  group('enrolment', () {
    test('lessons open one after the other', () {
      final start = enrolment(python);
      expect(start.isLessonOpen(python, 0), isTrue);
      expect(start.isLessonOpen(python, 1), isFalse);
      final next = start.completeLesson(python.lessons.first.id, now);
      expect(next.isLessonOpen(python, 1), isTrue);
      expect(next.progress(python), 0.25);
      expect(next.nextLesson(python), python.lessons[1]);
    });

    test('the certificate needs lessons, project and quiz in that order', () {
      var e = enrolment(python, lessons: 4);
      expect(e.stage(python), CourseStage.project);
      expect(e.submitProject(python.project, now), e);
      e = e
          .saveDraft(List.filled(minProjectWords, 'word').join(' '), {0, 1, 2})
          .submitProject(python.project, now);
      expect(e.stage(python), CourseStage.quiz);
      e = e.submitQuiz(0.5, now);
      expect(e.stage(python), CourseStage.quiz);
      e = e.submitQuiz(0.75, now);
      expect(e.stage(python), CourseStage.certified);
      expect(e.bestScore, 0.75);
      expect(e.reopenProject(), e);
      expect(e.certificateCode, matches(r'^CW-202603-[0-9A-F]{6}$'));
    });

    test('project problems are reported one at a time', () {
      const brief = ProjectBrief(title: '', brief: '', rubric: ['a', 'b']);
      expect(
        const ProjectWork(text: 'only three words').problem(brief),
        'Write 27 more words',
      );
      final long = ProjectWork(text: List.filled(40, 'w').join(' '));
      expect(long.problem(brief), 'Check every point');
    });

    test('three attempts a day, and the limit resets at midnight', () {
      var e = enrolment(python, lessons: 4);
      for (var i = 0; i < 4; i++) {
        e = e.submitQuiz(0.25, now);
      }
      expect(e.attempts, hasLength(3));
      expect(e.attemptsLeft(now), 0);
      expect(e.attemptsLeft(DateTime(2026, 3, 12)), 3);
    });

    test('a later pass keeps the first certificate date', () {
      final later = now.add(const Duration(days: 3));
      final e = enrolment(
        python,
        lessons: 4,
      ).submitQuiz(1, now).submitQuiz(1, later);
      expect(e.certifiedAt, now);
    });

    test('grading counts matching answers', () {
      expect(gradeQuiz(const [], const {}), 0);
      final right = {for (final (i, q) in python.quiz.indexed) i: q.answer};
      expect(gradeQuiz(python.quiz, right), 1);
      expect(gradeQuiz(python.quiz, {0: right[0]!}), 0.25);
    });
  });

  group('study plan', () {
    const rhythm = StudyRhythm(
      weekdays: {DateTime.wednesday, DateTime.friday},
      minutes: 15,
    );
    StudyPlan plan({
      List<(Course, Enrolment)>? of,
      StudyRhythm rhythm = rhythm,
      int today = 0,
    }) => StudyPlan(
      courses: of ?? [(python, enrolment(python))],
      rhythm: rhythm,
      now: now,
      minutesToday: today,
    );

    test('fills only study days and respects the minutes', () {
      final days = plan().days;
      expect(days.first.date, DateTime(2026, 3, 11));
      expect(days.map((d) => d.date.weekday).toSet(), {3, 5});
      expect(days.every((d) => d.minutes <= 15), isTrue);
      expect(
        days.expand((d) => d.lessons).map((l) => l.lesson),
        python.lessons,
      );
    });
    test('time already studied reduces today', () {
      expect(plan(today: 15).today, isNull);
      expect(plan(today: 15).days.first.date, DateTime(2026, 3, 13));
    });
    test('a long lesson still gets its own day', () {
      final short = plan(rhythm: const StudyRhythm(weekdays: {3}, minutes: 5));
      expect(short.days, hasLength(4));
      expect(short.days.every((d) => d.lessons.length == 1), isTrue);
    });
    test('the focus course comes first, then the most advanced', () {
      final sql = courses[2];
      final both = [
        (python, enrolment(python, lessons: 3)),
        (sql, enrolment(sql)),
      ];
      expect(plan(of: both).days.first.lessons.first.course, python);
      final focused = [both.first, (sql, enrolment(sql, focus: true))];
      expect(plan(of: focused).days.first.lessons.first.course, sql);
    });
    test('no study days means no plan', () {
      expect(plan(rhythm: const StudyRhythm(weekdays: {})).days, isEmpty);
    });
    test('knows when a course ends', () {
      final p = plan();
      expect(p.finishOf(python.id), p.days.last.date);
      expect(p.finishOf('other'), isNull);
    });
  });

  test('week streak ignores the open week until its goal is met', () {
    StudyEntry entry(DateTime at, int minutes) => StudyEntry(
      id: '$at',
      courseId: 'c',
      lessonId: 'l',
      at: at,
      minutes: minutes,
    );
    final past = [
      entry(DateTime(2026, 3, 8, 23), 30),
      entry(DateTime(2026, 2, 23), 30),
    ];
    expect(StudyStats(past).weekStreak(now, 30), 2);
    expect(
      StudyStats([
        ...past,
        entry(DateTime(2026, 3, 9), 30),
      ]).weekStreak(now, 30),
      3,
    );
    expect(StudyStats(past).minutesInWeek(now), 0);
  });

  group('community', () {
    Review review(int rating) => Review(
      id: '$rating',
      courseId: 'c',
      author: 'a',
      rating: rating,
      text: '',
      at: now,
    );
    test('the average has one decimal', () {
      expect(averageRating([review(5), review(4), review(4)]), 4.3);
      expect(averageRating(const []), isNull);
    });
    test('reviews need half of the lessons', () {
      expect(canReview(python, null), isFalse);
      expect(canReview(python, enrolment(python, lessons: 1)), isFalse);
      expect(canReview(python, enrolment(python, lessons: 2)), isTrue);
    });
    test('votes toggle and deleting the solution reopens a question', () {
      final thread = Thread(
        id: 't',
        courseId: 'c',
        author: 'a',
        title: '',
        body: '',
        at: now,
        votes: 2,
      );
      expect(thread.toggleVote().votes, 3);
      expect(thread.toggleVote().toggleVote(), thread);
      final solved = thread
          .addReply(Reply(id: 'r', author: 'b', text: 'x', at: now))
          .markSolved('r');
      expect(solved.isSolved, isTrue);
      expect(sortThreads([solved], ThreadSort.open), isEmpty);
      expect(solved.removeReply('r').isSolved, isFalse);
    });
  });

  test('catalogue combines search, filters and order', () {
    List<String> find(CourseQuery q) => [
      for (final c in q.apply(
        courses,
        teacherNames: const {'t1': 'Marcus Obi'},
        ratings: const {'c0': 4.9},
        saved: const {'c4'},
      ))
        c.id,
    ];
    expect(find(const CourseQuery(text: 'marcus')), ['c1', 'c2']);
    expect(find(const CourseQuery(text: 'joining')), ['c2']);
    expect(find(const CourseQuery(savedOnly: true)), ['c4']);
    expect(find(const CourseQuery(category: 'Code', level: Level.beginner)), [
      'c1',
    ]);
    expect(find(const CourseQuery(sort: CourseSort.rating)).first, 'c0');
    expect(find(const CourseQuery(maxMinutes: 20)), isNot(contains('c1')));
  });

  test('notes sort pinned first and export in lesson order', () {
    Note note(
      String id,
      int lesson, {
      bool pinned = false,
      String quote = '',
    }) => Note(
      id: id,
      courseId: python.id,
      lessonId: python.lessons[lesson].id,
      text: 'Text $id',
      quote: quote,
      pinned: pinned,
      updatedAt: now.add(Duration(minutes: lesson)),
    );
    final notes = [note('b', 1, quote: 'Loop'), note('a', 0, pinned: true)];
    expect(findNotes(notes).map((n) => n.id), ['a', 'b']);
    expect(findNotes(notes, text: 'loop').single.id, 'b');
    expect(
      notesToMarkdown(notes, courses),
      '# Practical Python\n\n## Names and values\n\nText a\n\n'
      '## Lists and loops\n\n> Loop\n\nText b',
    );
  });

  test('inbox shows answers from others and the next step', () {
    final thread = Thread(
      id: 't',
      courseId: python.id,
      author: 'Me',
      title: '',
      body: '',
      at: now,
      replies: [
        Reply(id: 'r1', author: 'Me', text: 'edit', at: now),
        Reply(id: 'r2', author: 'Ada', text: 'answer', at: now),
      ],
    );
    final notices = noticesFor(
      now: now,
      userName: 'Me',
      courses: [python],
      enrolments: [enrolment(python, lessons: 4)],
      threads: [thread],
      teacherNames: const {},
      following: const {},
      today: null,
    );
    expect(notices.map((n) => n.kind).toSet(), {
      NoticeKind.reply,
      NoticeKind.project,
    });
    expect(notices.where((n) => n.kind == NoticeKind.reply), hasLength(1));
  });

  test('enrolments survive a round trip through JSON', () {
    for (final json in mockSeed['enrolments']!) {
      final e = enrolmentFromJson(json);
      expect(enrolmentFromJson(enrolmentToJson(e)), e);
    }
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'courseway',
    seed: mockSeed,
    app: (s) => CoursewayApp(services: s),
  );
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('enrols, reads a lesson and finishes it', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'finance');
    await settle(tester);
    await tester.open(find.text('Startup Finance Basics'));
    await tester.tap(find.text('Enrol for free'));
    await settle(tester);
    await tester.tap(find.text('Start learning'));
    await settle(tester);
    expect(find.text('Answer the question to finish'), findsOneWidget);
    await tester.open(find.text('Profit is always wrong'));
    expect(find.text('Answer the question to finish'), findsOneWidget);
    await tester.open(find.text('Customers pay later than it spends'));
    expect(find.text('Next: Margins'), findsOneWidget);
    await close(tester);
  });

  testWidgets('passes a quiz and receives the certificate', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Learning'));
    await settle(tester);
    await tester.open(find.text('Everyday Negotiation'));
    await tester.tap(find.text('Take the final quiz'));
    await settle(tester);
    for (final item in courses[7].quiz) {
      await tester.open(find.text(item.options[item.answer]));
    }
    await tester.tap(find.text('Submit answers'));
    await settle(tester);
    expect(find.text('Passed'), findsOneWidget);
    await tester.tap(find.text('View certificate'));
    await settle(tester);
    expect(find.text('Alex Morgan'), findsOneWidget);
    await close(tester);
  });

  testWidgets('deletes a note and restores it', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Notebook'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'hair dryer');
    await settle(tester);
    await tester.tap(find.textContaining('Hair dryer'));
    await settle(tester);
    await tester.tap(find.byTooltip('Delete note'));
    await settle(tester);
    expect(find.text('No matching notes'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.textContaining('Hair dryer'), findsOneWidget);
    await close(tester);
  });
}
