/// Rounds to whole cents so repeated sums never drift.
double roundCents(num value) => (value * 100).round() / 100;

double sumMoney(Iterable<double> values) =>
    roundCents(values.fold<double>(0, (sum, value) => sum + value));

DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

DateTime addMonths(DateTime month, int count) =>
    DateTime(month.year, month.month + count);

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// Whole calendar days from [a] to [b], independent of daylight saving.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
