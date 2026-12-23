import 'dart:math' as math;

import 'package:hydrate/core/core.dart';

import 'hydration.dart';
import 'hydration_book.dart';

/// Waking hours in minutes after midnight. Bedtime may be past midnight.
class Rhythm extends Equatable {
  const Rhythm({required this.wake, required this.sleep});

  final int wake;
  final int sleep;

  int get awakeMinutes => (sleep - wake + 1440) % 1440;

  /// Share of the drinking window that has passed. The last hour before bed is
  /// kept free.
  double elapsed(DateTime now) {
    final window = math.max(60, awakeMinutes - 60);
    final minute = now.hour * 60 + now.minute;
    final sinceWake = minute - wake;
    // After midnight but before a late bedtime, the day is over.
    if (sinceWake < 0) return sleep < wake && minute < sleep ? 1 : 0;
    return (sinceWake / window).clamp(0, 1);
  }

  /// Volume that keeps you on track at [now].
  int expected(int goal, DateTime now) => (goal * elapsed(now)).round();

  @override
  List<Object?> get props => [wake, sleep];
}

class Reminder extends Equatable {
  const Reminder(this.at, {this.amount = 0, this.skipped = false});

  final DateTime at;

  /// Suggested volume; zero for past reminders.
  final int amount;

  /// True when being ahead makes this one unnecessary.
  final bool skipped;

  @override
  List<Object?> get props => [at, amount, skipped];
}

/// Today's reminders, spreading what is left over the remaining slots. With
/// [skipWhenAhead], slots are dropped until the plan catches up with [total].
List<Reminder> planReminders({
  required Rhythm rhythm,
  required int everyMinutes,
  required int goal,
  required int total,
  required DateTime now,
  bool skipWhenAhead = true,
}) {
  final day = now.dateOnly;
  final slots = [
    for (
      var offset = everyMinutes;
      offset <= rhythm.awakeMinutes - 60;
      offset += everyMinutes
    )
      DateTime(day.year, day.month, day.day, 0, rhythm.wake + offset),
  ];
  bool skips(DateTime slot) =>
      total >= goal ||
      (skipWhenAhead &&
          total >= rhythm.expected(goal, slot) &&
          slot.isAfter(now));
  final open = slots.where((s) => s.isAfter(now) && !skips(s)).length;
  final each = open == 0
      ? 0
      : ((math.max(0, goal - total) / open) / 50).ceil() * 50;
  return [
    for (final slot in slots)
      if (!slot.isAfter(now))
        Reminder(slot)
      else if (skips(slot))
        Reminder(slot, skipped: true)
      else
        Reminder(slot, amount: each),
  ];
}

/// Milligrams of caffeine still active at [time], with a five-hour half-life.
double activeCaffeine(HydrationBook book, DateTime time) {
  var total = 0.0;
  for (final drink in book.since(time.subtract(const Duration(hours: 36)))) {
    if (drink.at.isAfter(time)) continue;
    final dose = book.of(drink).caffeineIn(drink.millilitres);
    final hours = time.difference(drink.at).inMinutes / 60;
    total += dose * math.pow(0.5, hours / 5);
  }
  return total;
}

/// When active caffeine falls below [threshold] milligrams, assuming no more is
/// taken. Null when it already has.
DateTime? caffeineClearAt(
  HydrationBook book,
  DateTime now, {
  double threshold = 50,
}) {
  final active = activeCaffeine(book, now);
  if (active <= threshold) return null;
  final hours = 5 * math.log(active / threshold) / math.ln2;
  return now.add(Duration(minutes: (hours * 60).ceil()));
}

class Award extends Equatable {
  const Award(this.title, this.detail, this.current, this.target);

  final String title;
  final String detail;
  final int current;
  final int target;

  bool get earned => current >= target;
  double get progress => (current / target).clamp(0, 1);

  @override
  List<Object?> get props => [title, detail, current, target];
}

List<Award> awards(HydrationBook book) {
  final days = {for (final d in book.drinks) d.at.dateOnly};
  final met = days.where(book.metOn).length;
  final litres = book.drinks.fold<int>(0, (s, d) => s + d.millilitres) ~/ 1000;
  final early = {
    for (final d in book.drinks)
      if (d.at.hour < 8) d.at.dateOnly,
  }.length;
  final kinds = {for (final d in book.drinks) d.beverageId}.length;
  final boosted = days
      .where((d) => book.boostOn(d).extra > 0 && book.metOn(d))
      .length;
  final gentle = days
      .where((d) => book.metOn(d) && book.caffeineOn(d) == 0)
      .length;
  return [
    Award('First wave', 'Reach your goal once', met, 1),
    Award(
      'Steady current',
      'Reach your goal 7 days in a row',
      book.bestStreak(),
      7,
    ),
    Award('Deep water', 'Reach your goal on 30 days', met, 30),
    Award('Hundred litres', 'Drink 100 litres in total', litres, 100),
    Award('Morning tide', 'Drink before 8 am on 14 days', early, 14),
    Award('Taster', 'Log 8 different drinks', kinds, 8),
    Award('Heat proof', 'Reach a raised goal 3 times', boosted, 3),
    Award(
      'Clear head',
      'Reach your goal without caffeine 10 times',
      gentle,
      10,
    ),
  ];
}

String drinksCsv(HydrationBook book) => [
  'date,time,drink,volume_ml,hydration_ml,caffeine_mg,sugar_g',
  for (final d in [...book.drinks]..sort((a, b) => b.at.compareTo(a.at)))
    [
      dayKey(d.at),
      Fmt.time(d.at),
      '"${book.of(d).name.replaceAll('"', '""')}"',
      d.millilitres,
      book.hydration(d),
      book.of(d).caffeineIn(d.millilitres),
      book.of(d).sugarIn(d.millilitres),
    ].join(','),
].join('\n');
