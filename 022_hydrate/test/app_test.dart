import 'package:hydrate/app.dart';
import 'package:hydrate/data/mock_seed.dart';
import 'package:hydrate/domain/hydration.dart';
import 'package:hydrate/domain/hydration_book.dart';
import 'package:hydrate/domain/rhythm.dart';
import 'package:hydrate/domain/user_prefs.dart';

import 'support/test_app.dart';

const _water = Beverage(
  id: 'water',
  name: 'Water',
  factor: 1,
  icon: 'water',
  color: 0,
);
const _coffee = Beverage(
  id: 'coffee',
  name: 'Coffee',
  factor: 0.9,
  icon: 'coffee',
  color: 0,
  caffeine: 40,
);

Drink _drink(int day, int ml, {String id = 'water', int hour = 9}) => Drink(
  id: '$day-$hour-$ml',
  beverageId: id,
  millilitres: ml,
  at: DateTime(2026, 5, day, hour),
);

HydrationBook _book(
  List<Drink> drinks, {
  List<GoalChange>? goals,
  List<DayBoost> boosts = const [],
}) => HydrationBook(
  drinks: drinks,
  beverages: const [_water, _coffee],
  goals: goals ?? [GoalChange(from: DateTime(2026), millilitres: 2000)],
  boosts: boosts,
);

Future<void> _pump(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'hydrate',
  seed: mockSeed,
  app: (s) => HydrateApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

int _left() {
  final text =
      find
              .textContaining('ml to go', skipOffstage: false)
              .evaluate()
              .single
              .widget
          as Text;
  return int.parse(text.data!.split(' ').first);
}

void main() {
  smokeTest(
    name: 'hydrate',
    seed: mockSeed,
    app: (s) => HydrateApp(services: s),
  );

  final today = DateTime(2026, 5, 10);

  group('book', () {
    test('streak survives an unfinished today and stops at a gap', () {
      final book = _book([
        _drink(10, 200),
        _drink(9, 2000),
        _drink(8, 2000),
        _drink(6, 2000),
        _drink(5, 2000),
        _drink(4, 2000),
      ]);
      expect(book.streak(today), 2);
      expect(book.bestStreak(), 3);
    });

    test('raising the goal leaves past days untouched', () {
      final book = _book(
        [_drink(8, 2000), _drink(10, 2000)],
        goals: [
          GoalChange(from: DateTime(2026, 5, 10), millilitres: 2500),
          GoalChange(from: DateTime(2026, 5), millilitres: 2000),
        ],
      );
      expect(book.metOn(DateTime(2026, 5, 8)), isTrue);
      expect(book.metOn(today), isFalse);
      expect(book.goalOn(DateTime(2026, 4)), 2000);
    });

    test('boosts add up but never pass the maximum', () {
      final day = DayBoost(day: today, activeMinutes: 60, hot: true);
      expect(day.extra, 1200);
      expect(_book([], boosts: [day]).goalOn(today), 3200);
      final extreme = day.copyWith(activeMinutes: 600, unwell: true);
      expect(_book([], boosts: [extreme]).goalOn(today), maxGoal);
    });

    test('drinks count by factor and average skips days before the first', () {
      final book = _book([_drink(9, 1000, id: 'coffee'), _drink(8, 2000)]);
      expect(book.totalOn(DateTime(2026, 5, 9)), 900);
      expect(book.average(7, today), 1450);
    });
  });

  test('suggested goal scales with weight and exercise', () {
    expect(suggestedGoal(weightKg: 70, activeMinutes: 0), 2450);
    expect(suggestedGoal(weightKg: 70, activeMinutes: 60), 3150);
  });

  group('rhythm', () {
    const day = Rhythm(wake: 7 * 60, sleep: 23 * 60);

    test('pace runs from waking to an hour before bed', () {
      expect(day.expected(2000, DateTime(2026, 5, 10, 6)), 0);
      expect(day.expected(2000, DateTime(2026, 5, 10, 14, 30)), 1000);
      expect(day.expected(2000, DateTime(2026, 5, 10, 22, 30)), 2000);
    });

    test('bedtime after midnight still belongs to the finished day', () {
      const late = Rhythm(wake: 10 * 60, sleep: 60);
      expect(late.awakeMinutes, 15 * 60);
      expect(late.elapsed(DateTime(2026, 5, 10, 0, 30)), 1);
      expect(late.elapsed(DateTime(2026, 5, 10, 5)), 0);
    });

    test('reminders split what is left and skip slots already covered', () {
      final now = DateTime(2026, 5, 10, 14, 30);
      final behind = planReminders(
        rhythm: day,
        everyMinutes: 120,
        goal: 2000,
        total: 800,
        now: now,
      );
      final open = behind.where((r) => r.amount > 0).toList();
      expect(open.map((r) => r.at.hour), [15, 17, 19, 21]);
      expect(open.first.amount, 300);
      final ahead = planReminders(
        rhythm: day,
        everyMinutes: 120,
        goal: 2000,
        total: 1500,
        now: now,
      );
      expect(ahead.where((r) => r.skipped).map((r) => r.at.hour), [15, 17]);
      final done = planReminders(
        rhythm: day,
        everyMinutes: 120,
        goal: 2000,
        total: 2000,
        now: now,
      );
      expect(done.any((r) => r.amount > 0), isFalse);
    });
  });

  test('caffeine halves every five hours', () {
    final book = _book([_drink(10, 500, id: 'coffee', hour: 8)]);
    expect(activeCaffeine(book, DateTime(2026, 5, 10, 8)), 200);
    expect(activeCaffeine(book, DateTime(2026, 5, 10, 13)), 100);
    expect(activeCaffeine(book, DateTime(2026, 5, 10, 7)), 0);
    expect(
      caffeineClearAt(book, DateTime(2026, 5, 10, 13)),
      DateTime(2026, 5, 10, 18),
    );
    expect(caffeineClearAt(_book([]), today), isNull);
  });

  test('volumes convert to fluid ounces', () {
    expect(VolumeUnit.oz.format(355), '12 oz');
    expect(VolumeUnit.ml.large(1850), '1.85 L');
  });

  testWidgets('quick cup adds to today and can be undone', (tester) async {
    await _pump(tester);
    final left = _left();
    await tester.ensureVisible(find.text('+250 ml'));
    await tester.pump();
    await tester.tap(find.text('+250 ml'));
    await settle(tester);
    expect(_left(), left - 250);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(_left(), left);
    await _close(tester);
  });

  testWidgets('a hot day raises the goal', (tester) async {
    await _pump(tester);
    final left = _left();
    await tester.open(find.text('Sweating more today?'));
    await tester.open(find.text('Hot or humid'));
    await tester.open(find.text('Apply'));
    expect(_left(), left + 500);
    expect(find.text('Because of hot day'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a drink used by a cup cannot be archived', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Drinks'));
    await settle(tester);
    await tester.open(find.text('Coffee'));
    await tester.tap(find.byTooltip('Archive drink'));
    await settle(tester);
    expect(find.textContaining('Mug still uses it'), findsOneWidget);
    await _close(tester);
  });
}
