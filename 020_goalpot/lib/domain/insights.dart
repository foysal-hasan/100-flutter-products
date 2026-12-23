import 'goal.dart';
import 'money.dart';

DateTime weekOf(DateTime date) =>
    DateTime(date.year, date.month, date.day - date.weekday + 1);

/// The user's own new savings: moves between pots and other people's money do
/// not count.
Iterable<Entry> ownSavings(List<Entry> entries) =>
    entries.where((e) => e.source != EntrySource.move && e.by.isEmpty);

/// Net savings per month for the [count] months ending with [now].
List<(DateTime, double)> monthlySavings(
  List<Entry> entries,
  DateTime now, {
  int count = 6,
}) => [
  for (var ago = count - 1; ago >= 0; ago--)
    (
      addMonths(now, -ago),
      sumMoney(
        ownSavings(entries)
            .where((e) => monthOf(e.date) == addMonths(now, -ago))
            .map((e) => e.amount),
      ),
    ),
];

/// Weeks in a row with a deposit. The current week does not break the streak
/// before it is over.
int savingStreak(List<Entry> entries, DateTime now) {
  final weeks = {
    for (final e in ownSavings(entries))
      if (e.amount > 0) weekOf(e.date),
  };
  var week = weekOf(now);
  if (!weeks.contains(week)) {
    week = DateTime(week.year, week.month, week.day - 7);
  }
  var streak = 0;
  while (weeks.contains(week)) {
    streak++;
    week = DateTime(week.year, week.month, week.day - 7);
  }
  return streak;
}

/// Where the deposits of the user came from.
Map<EntrySource, double> savingsBySource(List<Entry> entries) => {
  for (final source in EntrySource.values)
    if (source != EntrySource.move)
      source: sumMoney(
        ownSavings(
          entries,
        ).where((e) => e.source == source && e.amount > 0).map((e) => e.amount),
      ),
};

/// An achievement with how far the user has come.
class Award {
  const Award(this.title, this.icon, this.value, this.goal, this.unit);

  final String title;
  final String icon;
  final double value;
  final double goal;
  final String unit;

  bool get isEarned => value >= goal;
  double get ratio => goal <= 0 ? 1 : (value / goal).clamp(0.0, 1.0);
}

List<Award> awards(List<GoalProgress> pots, List<Entry> entries, DateTime now) {
  final streak = savingStreak(entries, now).toDouble();
  final own = ownSavings(entries).where((e) => e.amount > 0);
  final total = sumMoney(own.map((e) => e.amount));
  final auto = own.where((e) => e.source == EntrySource.auto).length.toDouble();
  final change = own
      .where((e) => e.source == EntrySource.roundUp)
      .length
      .toDouble();
  final treats = own
      .where((e) => e.source == EntrySource.habit)
      .length
      .toDouble();
  final done = pots
      .where((p) => !p.goal.isActive || p.isComplete)
      .length
      .toDouble();
  return [
    Award('First drop', 'drop', own.length.toDouble(), 1, 'deposits'),
    Award('Month of habit', 'flame', streak, 4, 'weeks in a row'),
    Award('Quarter of habit', 'flame', streak, 12, 'weeks in a row'),
    Award('Half a year of habit', 'flame', streak, 26, 'weeks in a row'),
    Award('Hands off', 'bolt', auto, 10, 'autosaves'),
    Award('Autopilot', 'bolt', auto, 50, 'autosaves'),
    Award('Penny wise', 'coin', change, 10, 'round-ups'),
    Award('Coin collector', 'coin', change, 50, 'round-ups'),
    Award('No thanks', 'coin', treats, 10, 'treats skipped'),
    Award('First thousand', 'star', total, 1000, 'saved'),
    Award('Ten thousand', 'star', total, 10000, 'saved'),
    Award('Fifty thousand', 'star', total, 50000, 'saved'),
    Award('Promise kept', 'flag', done, 1, 'full pots'),
    Award('Hat-trick', 'flag', done, 3, 'full pots'),
    Award('Dream machine', 'flag', done, 10, 'full pots'),
  ];
}

enum EntryFilter {
  all('All'),
  deposits('Deposits'),
  withdrawals('Taken out'),
  automatic('Automatic'),
  moves('Moved');

  const EntryFilter(this.label);

  final String label;

  bool matches(Entry e) => switch (this) {
    all => true,
    deposits => e.amount > 0 && e.source != EntrySource.move,
    withdrawals => e.amount < 0 && e.source != EntrySource.move,
    automatic =>
      e.source == EntrySource.auto || e.source == EntrySource.roundUp,
    moves => e.source == EntrySource.move,
  };
}
