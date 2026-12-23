import 'package:taskflow/app.dart';
import 'package:taskflow/data/mock_seed.dart';
import 'package:taskflow/domain/insights.dart';
import 'package:taskflow/domain/planning.dart';
import 'package:taskflow/domain/project.dart';
import 'package:taskflow/domain/quick_add.dart';
import 'package:taskflow/domain/recurrence.dart';
import 'package:taskflow/domain/task.dart';
import 'package:taskflow/domain/task_filter.dart';

import 'support/test_app.dart';

// A Sunday.
final _now = DateTime(2026, 5, 10, 9);

DateTime _day(int offset) => DateTime(2026, 5, 10 + offset);

Task _task(
  String id, {
  int? due = 0,
  TaskPriority priority = TaskPriority.low,
  int estimate = 0,
  Recurrence? recurrence,
  List<String> labels = const [],
  int? doneOn,
}) => Task(
  id: id,
  title: id,
  createdAt: _now,
  projectId: 'p',
  due: due == null ? null : _day(due),
  priority: priority,
  estimate: estimate,
  recurrence: recurrence,
  labelIds: labels,
  completedAt: doneOn == null ? null : _day(doneOn),
);

void main() {
  smokeTest(
    name: 'taskflow',
    seed: mockSeed,
    app: (s) => TaskflowApp(services: s),
  );

  group('planning', () {
    test('only open tasks before now are overdue', () {
      expect(_task('a', due: -1).isOverdue(_now), isTrue);
      expect(_task('a', due: -1, doneOn: 0).isOverdue(_now), isFalse);
      expect(_task('b').isOverdue(_now), isFalse);
      final timed = _task(
        'c',
      ).copyWith(due: () => DateTime(2026, 5, 10, 8), hasTime: true);
      expect(timed.isOverdue(_now), isTrue);
    });

    test('sorts by date then priority, undated and done last', () {
      final sorted = sortTasks([
        _task('done', due: -3, doneOn: 0),
        _task('undated', due: null),
        _task('low'),
        _task('high', priority: TaskPriority.high),
      ]);
      expect(sorted.map((t) => t.id), ['high', 'low', 'undated', 'done']);
    });

    test('workload counts overdue work against today only', () {
      final tasks = [
        _task('late', due: -2, estimate: 60),
        _task('today', estimate: 90),
        _task('later', due: 1, estimate: 30),
        _task('unknown'),
      ];
      final today = Workload.of(tasks, _now, _now, 120);
      expect(today.planned, 150);
      expect(today.isOverbooked, isTrue);
      expect(today.unestimated, 1);
      expect(Workload.of(tasks, _day(1), _now, 120).planned, 30);
    });

    test('alerts cover overdue work, full days and deadlines', () {
      final alerts = plannerAlerts(
        tasks: [_task('late', due: -2), _task('big', due: 1, estimate: 400)],
        projects: [
          Project(id: 'p', name: 'P', color: 0, deadline: _day(3)),
          Project(id: 'old', name: 'Old', color: 0, deadline: _day(-9)),
        ],
        now: _now,
        capacity: 300,
      );
      expect(alerts.map((a) => a.kind), [
        AlertKind.overdue,
        AlertKind.overbooked,
        AlertKind.deadline,
      ]);
      expect(alerts.first.body, 'Overdue by 2 days');
    });
  });

  group('recurrence', () {
    test('monthly rules clamp and return to their anchor day', () {
      const rule = Recurrence(RecurrenceUnit.month, anchorDay: 31);
      final february = rule.next(DateTime(2026, 1, 31));
      expect(february, DateTime(2026, 2, 28));
      expect(rule.next(february), DateTime(2026, 3, 31));
    });

    test('weekday rules skip the weekend', () {
      const rule = Recurrence(RecurrenceUnit.weekday);
      expect(rule.next(DateTime(2026, 5, 8)), DateTime(2026, 5, 11));
    });

    test('completing creates one future occurrence with fresh subtasks', () {
      final task = _task(
        'a',
        due: -10,
        recurrence: const Recurrence(RecurrenceUnit.day, every: 3),
      ).copyWith(subtasks: [const Subtask(title: 's', done: true)]);
      final (:done, :next) = completeTask(task, _now, newId: () => 'b');
      expect(done.isDone, isTrue);
      expect(next!.id, 'b');
      expect(next.due, _day(2));
      expect(next.subtasks.single.done, isFalse);
      expect(completeTask(_task('x'), _now, newId: () => 'y').next, isNull);
    });

    test('removing the date removes the rule', () {
      final task = _task(
        'a',
        recurrence: const Recurrence(RecurrenceUnit.week),
      ).rescheduled(null);
      expect(task.due, isNull);
      expect(task.recurrence, isNull);
    });
  });

  group('quick add', () {
    const projects = [
      Project(id: 'p1', name: 'Website relaunch', color: 0),
      Project(id: 'p2', name: 'Old website', color: 0, archived: true),
    ];
    const labels = [Label(id: 'l1', name: 'Quick win', color: 0)];
    QuickAdd parse(String text) =>
        QuickAdd.parse(text, now: _now, projects: projects, labels: labels);

    test('recognises every field', () {
      final r = parse('Call Lena tomorrow 14:30 #web @quick !high ~1h30m');
      expect(r.title, 'Call Lena');
      expect(r.due, DateTime(2026, 5, 11, 14, 30));
      expect(r.hasTime, isTrue);
      expect(r.project!.id, 'p1');
      expect(r.labels.single.id, 'l1');
      expect(r.priority, TaskPriority.high);
      expect(r.estimate, 90);
    });

    test('keeps unknown tags and ambiguous words in the title', () {
      expect(parse('Fix #unknown bug').title, 'Fix #unknown bug');
      expect(parse('Buy sun cream').due, isNull);
    });

    test('weekdays point to the coming one, never today', () {
      expect(parse('Rest on sunday').due, _day(7));
      expect(parse('Review monday').due, _day(1));
    });

    test('a time that passed moves to tomorrow', () {
      expect(parse('Stretch 8am').due, DateTime(2026, 5, 11, 8));
      expect(parse('Stretch 10am').due, DateTime(2026, 5, 10, 10));
    });

    test('repeat phrases set a rule and a first date', () {
      final weekly = parse('Review every friday');
      expect(weekly.recurrence, const Recurrence(RecurrenceUnit.week));
      expect(weekly.due, _day(5));
      expect(parse('Sync every 2 weeks').recurrence!.every, 2);
      expect(parse('Standup every weekday').due, _day(1));
    });
  });

  group('filters and insights', () {
    test('combines criteria and searches comments', () {
      final tasks = [
        _task('Alpha', labels: ['l1'], priority: TaskPriority.high),
        _task('Beta', due: 3).copyWith(
          comments: [TaskComment(author: 'A', body: 'Ask legal', at: _now)],
        ),
        _task('Gamma', due: null, doneOn: 0),
      ];
      List<String> ids(TaskFilter f) => [
        for (final t in f.apply(tasks, _now)) t.id,
      ];
      expect(ids(const TaskFilter(query: 'legal')), ['Beta']);
      expect(ids(const TaskFilter(labelIds: {'l1', 'l9'})), ['Alpha']);
      expect(ids(const TaskFilter(window: DueWindow.none)), isEmpty);
      expect(ids(const TaskFilter(window: DueWindow.none, includeDone: true)), [
        'Gamma',
      ]);
      expect(ids(const TaskFilter(sort: TaskSort.priority)), ['Alpha', 'Beta']);
    });

    test('streak survives an unfinished today and stops at a gap', () {
      final tasks = [
        _task('a', doneOn: -1),
        _task('b', doneOn: -2),
        _task('c', doneOn: -4),
      ];
      expect(goalStreak(tasks, _now, 1), 2);
      expect(goalStreak(tasks, _now, 2), 0);
      expect(completionsPerDay(tasks, _now), [0, 0, 1, 0, 1, 1, 0]);
      expect(completionRate(const []), 0);
    });

    test('on-time rate ignores undated tasks', () {
      expect(
        onTimeRate([
          _task('a', due: -1, doneOn: -1),
          _task('b', due: -3, doneOn: -1),
          _task('c', due: null, doneOn: -1),
        ]),
        0.5,
      );
    });
  });

  test('a template round trip keeps sections and offsets', () {
    const project = Project(id: 'p', name: 'Move', color: 1, sections: ['A']);
    final template = templateFromProject(project, [
      _task('first', due: 2).copyWith(section: () => 'A'),
      _task('second', due: 5),
      _task('undated', due: null),
    ], id: 't');
    expect(template.items.map((i) => i.dayOffset), [0, 3, null]);
    var id = 0;
    final plan = instantiateTemplate(
      template,
      name: 'Again',
      start: DateTime(2026, 12, 30),
      now: _now,
      newId: () => '${id++}',
    );
    expect(plan.project.sections, ['A']);
    expect(plan.project.deadline, DateTime(2027, 1, 2));
    expect(plan.tasks[1].due, DateTime(2027, 1, 2));
    expect(plan.tasks.every((t) => t.projectId == plan.project.id), isTrue);
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'taskflow',
    seed: mockSeed,
    app: (s) => TaskflowApp(services: s),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('completes a task and undoes it', (tester) async {
    await launch(tester);
    await tester.open(find.text('Send invoice to Northwind Studio'));
    await tester.tap(find.text('Mark complete'));
    await settle(tester);
    expect(find.text('Reopen task'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Mark complete'), findsOneWidget);
    await close(tester);
  });

  testWidgets('quick add files a task into its project', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Add task'));
    await settle(tester);
    await tester.enterText(
      find.byType(TextField),
      'Order new chairs #home ~20m',
    );
    await settle(tester);
    expect(find.text('20m'), findsWidgets);
    await tester.tap(find.text('Add task').last);
    await settle(tester);
    await tester.tap(find.text('Browse'));
    await settle(tester);
    await tester.open(find.text('Home'));
    await tester.scrollUntilVisible(find.text('Order new chairs'), 200);
    expect(find.text('Order new chairs'), findsOneWidget);
    await close(tester);
  });

  testWidgets('planning the day clears an overdue task', (tester) async {
    await launch(tester);
    await tester.open(find.text('Plan my day'));
    expect(find.text('Call the insurance office'), findsWidgets);
    await tester.open(find.text('Tomorrow'));
    expect(find.text('Send invoice to Northwind Studio'), findsWidgets);
    await tester.tap(find.text('Undo step'));
    await settle(tester);
    expect(find.text('Call the insurance office'), findsWidgets);
    await close(tester);
  });
}
