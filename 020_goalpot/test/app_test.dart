import 'package:goalpot/app.dart';
import 'package:goalpot/data/mock_seed.dart';
import 'package:goalpot/domain/alerts.dart';
import 'package:goalpot/domain/goal.dart';
import 'package:goalpot/domain/insights.dart';
import 'package:goalpot/domain/rule.dart';
import 'package:goalpot/domain/sharing_out.dart';
import 'support/test_app.dart';

final _now = DateTime(2026, 4, 11);

Goal _goal({
  String id = 'g',
  double target = 1000,
  int priority = 0,
  DateTime? deadline,
}) => Goal(
  id: id,
  name: 'Test',
  icon: 'home',
  color: 0xFF000000,
  target: target,
  created: DateTime(2026),
  deadline: deadline ?? DateTime(2026, 8),
  priority: priority,
);

Entry _entry(
  String id,
  double amount, {
  String goal = 'g',
  DateTime? date,
  EntrySource source = EntrySource.manual,
  String by = '',
}) => Entry(
  id: id,
  goalId: goal,
  amount: amount,
  date: date ?? DateTime(2026, 2),
  source: source,
  by: by,
);

GoalProgress _pot(Goal goal, [List<Entry> entries = const [], DateTime? now]) =>
    GoalProgress(goal, entries, now ?? _now);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'goalpot',
    seed: mockSeed,
    app: (s) => GoalPotApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'goalpot',
    seed: mockSeed,
    app: (s) => GoalPotApp(services: s),
  );

  group('progress', () {
    test('projects completion from the average pace', () {
      final p = _pot(_goal(), [_entry('1', 600), _entry('2', -100)]);
      expect(p.saved, 500);
      expect(p.dailyPace, 5);
      expect(p.projected, DateTime(2026, 7, 20));
      expect(p.isOnTrack, isTrue);
    });

    test('empty and complete goals are handled', () {
      expect(_pot(_goal()).projected, isNull);
      final done = _pot(_goal(), [_entry('1', 1200)]);
      expect(done.isComplete, isTrue);
      expect(done.ratio, 1);
    });

    test('milestones keep the first day they were reached', () {
      final p = _pot(_goal(), [
        _entry('1', 500, date: DateTime(2026, 1, 5)),
        _entry('2', -300, date: DateTime(2026, 1, 10)),
        _entry('3', 400, date: DateTime(2026, 1, 20)),
      ]);
      expect(p.milestones, {
        25: DateTime(2026, 1, 5),
        50: DateTime(2026, 1, 5),
      });
    });

    test('withdrawals stay within the pot', () {
      final p = _pot(_goal(), [_entry('1', 80)]);
      expect(p.validateAmount(80, isDeposit: false), isNull);
      expect(p.validateAmount(80.01, isDeposit: false), isNotNull);
      expect(p.validateAmount(0, isDeposit: true), isNotNull);
      expect(p.validateAmount(5000, isDeposit: true), isNull);
    });

    test('what if answers with a day', () {
      final p = _pot(_goal());
      expect(p.doneWith(250), DateTime(2026, 7, 11));
      expect(
        _pot(_goal(), const [], DateTime(2026, 1, 31)).doneWith(500),
        DateTime(2026, 2, 28),
      );
      expect(p.doneWith(0), isNull);
    });
  });

  group('autosave', () {
    SaveRule rule({
      double amount = 100,
      Cadence cadence = Cadence.monthly,
      double step = 0,
      DateTime? next,
    }) => SaveRule(
      id: 'r',
      goalId: 'g',
      kind: RuleKind.schedule,
      amount: amount,
      cadence: cadence,
      step: step,
      nextOn: next ?? DateTime(2026, 1, 31),
      anchorDay: (next ?? DateTime(2026, 1, 31)).day,
    );

    test('catches up on missed months and keeps the day', () {
      final result = rule().run(_pot(_goal()), _now);
      expect(result.entries.map((e) => e.date), [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
      ]);
      expect(result.rule.nextOn, DateTime(2026, 4, 30));
      expect(result.entries.map((e) => e.id).toSet().length, 3);
    });

    test('tops up the pot, then pauses', () {
      final result = rule(
        amount: 400,
      ).run(_pot(_goal(), [_entry('1', 500)]), _now);
      expect(result.entries.map((e) => e.amount), [400, 100]);
      expect(result.rule.paused, isTrue);
    });

    test('ladders raise the amount every time', () {
      final result = rule(
        amount: 1,
        step: 1,
        cadence: Cadence.weekly,
        next: DateTime(2026, 3, 28),
      ).run(_pot(_goal()), _now);
      expect(result.entries.map((e) => e.amount), [1, 2, 3]);
      expect(result.rule.amount, 4);
    });

    test('nothing happens before the date', () {
      final early = rule(next: DateTime(2026, 4, 12));
      final result = early.run(_pot(_goal()), _now);
      expect(result.entries, isEmpty);
      expect(result.rule, early);
    });

    test('round-ups keep the change', () {
      SaveRule up(double unit, [int times = 1]) => SaveRule(
        id: 'u',
        goalId: 'g',
        kind: RuleKind.roundUp,
        amount: unit,
        multiplier: times,
      );
      expect(up(1).spareChange(3.40), 0.60);
      expect(up(1, 3).spareChange(3.40), 1.80);
      expect(up(5).spareChange(11.01), 3.99);
      expect(up(1).spareChange(4), 0);
    });
  });

  group('sharing out', () {
    final small = _pot(_goal(id: 'a', target: 30), const []);
    final big = _pot(_goal(id: 'b', priority: 1), const []);

    test('equal parts never overfill and lose no cent', () {
      final result = shareOut(100, [small, big], ShareMode.equal);
      expect(result.parts, {'a': 30.0, 'b': 70.0});
      expect(result.rest, 0);
      final odd = shareOut(0.05, [
        big,
        _pot(_goal(id: 'c', priority: 2)),
      ], ShareMode.equal);
      expect(odd.parts['b']! + odd.parts['c']!, closeTo(0.05, 1e-9));
    });

    test('in order fills the first pot first', () {
      final result = shareOut(40, [big, small], ShareMode.priority);
      expect(result.parts, {'a': 30.0, 'b': 10.0});
    });

    test('by need favours close dates', () {
      final soon = _pot(_goal(id: 's', deadline: DateTime(2026, 5, 11)));
      final later = _pot(_goal(id: 'l', deadline: DateTime(2027, 4, 11)));
      final parts = shareOut(120, [soon, later], ShareMode.need).parts;
      expect(parts['s'], greaterThan(parts['l']! * 5));
    });

    test('money that fits nowhere is returned', () {
      expect(shareOut(50, [small], ShareMode.need).rest, 20);
    });
  });

  test('the streak counts weeks and spares the running one', () {
    // 11 April 2026 is a Saturday.
    final entries = [
      _entry('1', 5, date: DateTime(2026, 4, 5)),
      _entry('2', 5, date: DateTime(2026, 3, 24)),
      _entry('3', 5, date: DateTime(2026, 3, 10)),
    ];
    expect(savingStreak(entries, _now), 2);
    expect(
      savingStreak([
        ...entries,
        _entry('4', 5, date: DateTime(2026, 4, 7)),
      ], _now),
      3,
    );
    expect(savingStreak(entries, DateTime(2026, 4, 14)), 0);
  });

  test('moves and other people do not count as own savings', () {
    final months = monthlySavings([
      _entry('1', 100, date: _now),
      _entry('2', 50, date: _now, source: EntrySource.move),
      _entry('3', 70, date: _now, by: 'Leo'),
      _entry('4', -30, date: _now),
    ], _now);
    expect(months.last.$2, 70);
    expect(months.length, 6);
  });

  test('alerts tell full, late and close pots apart', () {
    final full = _pot(_goal(id: 'f'), [_entry('1', 1000, goal: 'f')]);
    final behind = _pot(_goal(id: 'b'), [_entry('2', 10, goal: 'b')]);
    final close = _pot(_goal(id: 'c', deadline: DateTime(2026, 4, 30)));
    final kinds = potAlerts([
      behind,
      close,
      full,
    ], _now).map((a) => (a.kind, a.goal.id));
    expect(kinds, [
      (AlertKind.full, 'f'),
      (AlertKind.behind, 'b'),
      (AlertKind.deadline, 'c'),
    ]);
  });

  testWidgets('deposits into a pot and undoes it', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Lisbon in spring'));
    await tester.tap(find.text('Deposit'));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('entry_amount')), '9999');
    await tester.ensureVisible(find.text('Confirm deposit'));
    await tester.tap(find.text('Confirm deposit'));
    await settle(tester);
    expect(find.textContaining('is missing'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('entry_amount')), '70');
    await settle(tester);
    await tester.ensureVisible(find.text('Confirm deposit'));
    await tester.tap(find.text('Confirm deposit'));
    await settle(tester);
    expect(find.text(r'$1,700.00'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text(r'$1,630.00'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('due autosaves are booked once when the app opens', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tap(find.byTooltip('News'));
    await settle(tester);
    await tester.open(find.text(r'$90.00 saved for New laptop'));
    await settle(tester);
    expect(find.text(r'$840.00'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('finishes a full pot', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Pottery course'));
    await tester.tap(find.text('Spend it and finish'));
    await settle(tester);
    expect(find.text('Pottery course'), findsNothing);
    await tester.open(find.textContaining('dreams you already made'));
    expect(find.text('Pottery course'), findsOneWidget);
    await _finish(tester);
  });
}
