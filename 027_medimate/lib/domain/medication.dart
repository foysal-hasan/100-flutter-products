import 'package:medimate/core/core.dart';

enum MedForm {
  tablet('Tablet', 'tablet'),
  capsule('Capsule', 'capsule'),
  liquid('Liquid', 'ml'),
  drops('Drops', 'drop'),
  inhaler('Inhaler', 'puff'),
  injection('Injection', 'dose');

  const MedForm(this.label, this.unit);

  final String label;

  /// Singular unit of one dose.
  final String unit;
}

enum Repeat {
  daily('Every day'),
  weekdays('Certain days'),
  interval('Every few days'),
  asNeeded('As needed');

  const Repeat(this.label);

  final String label;
}

enum MealTiming {
  any('Any time'),
  before('Before food'),
  withFood('With food'),
  after('After food');

  const MealTiming(this.label);

  final String label;
}

/// A medication exactly as the user described it. The app never suggests
/// doses, times or limits.
class Medication extends Entity {
  const Medication({
    required this.id,
    required this.name,
    required this.strength,
    required this.startDate,
    this.personId = 'me',
    this.form = MedForm.tablet,
    this.color = 0xFF0891B2,
    this.repeat = Repeat.daily,
    this.weekdays = const [],
    this.intervalDays = 2,
    this.times = const [480],
    this.quantity = 1,
    this.stock = 0,
    this.endDate,
    this.pausedFrom,
    this.meal = MealTiming.any,
    this.contactId,
    this.notes = '',
    this.minHoursBetween,
    this.maxPerDay,
  });

  @override
  final String id;
  final String personId;
  final String name;
  final String strength;
  final MedForm form;

  /// ARGB value of the drawn pill.
  final int color;
  final Repeat repeat;

  /// Used with [Repeat.weekdays]; 1 is Monday.
  final List<int> weekdays;

  /// Used with [Repeat.interval].
  final int intervalDays;

  /// Dose times in minutes after midnight, ascending.
  final List<int> times;

  /// Units taken per dose; halves are allowed.
  final double quantity;
  final double stock;
  final DateTime startDate;

  /// Last day of a course, inclusive.
  final DateTime? endDate;

  /// No doses are planned from this day while paused.
  final DateTime? pausedFrom;
  final MealTiming meal;

  /// Prescriber in the contact list.
  final String? contactId;
  final String notes;

  /// Limits the user entered for [Repeat.asNeeded].
  final int? minHoursBetween;
  final int? maxPerDay;

  bool get isAsNeeded => repeat == Repeat.asNeeded;

  bool get isPaused => pausedFrom != null;

  bool hasEnded(DateTime now) =>
      endDate != null && endDate!.dateOnly.isBefore(now.dateOnly);

  /// Whether planned doses fall on [day].
  bool occursOn(DateTime day) {
    final date = day.dateOnly;
    if (isAsNeeded || date.isBefore(startDate.dateOnly)) return false;
    if (hasEnded(date)) return false;
    if (pausedFrom != null && !date.isBefore(pausedFrom!.dateOnly)) {
      return false;
    }
    return switch (repeat) {
      Repeat.daily => true,
      Repeat.weekdays => weekdays.contains(date.weekday),
      Repeat.interval => daysBetween(startDate, date) % intervalDays == 0,
      Repeat.asNeeded => false,
    };
  }

  Medication withStock(double value) =>
      _copy(stock: value.clamp(0, 9999).toDouble(), pausedFrom: pausedFrom);

  Medication paused(DateTime? from) => _copy(stock: stock, pausedFrom: from);

  Medication _copy({required double stock, required DateTime? pausedFrom}) =>
      Medication(
        id: id,
        personId: personId,
        name: name,
        strength: strength,
        form: form,
        color: color,
        repeat: repeat,
        weekdays: weekdays,
        intervalDays: intervalDays,
        times: times,
        quantity: quantity,
        stock: stock,
        startDate: startDate,
        endDate: endDate,
        pausedFrom: pausedFrom,
        meal: meal,
        contactId: contactId,
        notes: notes,
        minHoursBetween: minHoursBetween,
        maxPerDay: maxPerDay,
      );

  @override
  List<Object?> get props => [
    id,
    personId,
    name,
    strength,
    form,
    color,
    repeat,
    weekdays,
    intervalDays,
    times,
    quantity,
    stock,
    startDate,
    endDate,
    pausedFrom,
    meal,
    contactId,
    notes,
    minHoursBetween,
    maxPerDay,
  ];
}

/// Calendar days from [a] to [b], unaffected by daylight saving.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// `1`, `0.5` or `12`.
String formatAmount(double value) => value == value.roundToDouble()
    ? value.round().toString()
    : value.toStringAsFixed(1);

/// `1 tablet`, `2 puffs`, `5 ml`.
String formatQuantity(double value, MedForm form) {
  final plural = value > 1 && form != MedForm.liquid ? 's' : '';
  return '${formatAmount(value)} ${form.unit}$plural';
}

/// `Every day`, `Mon, Thu` or `Every 3 days`.
String describeRepeat(Medication med) => switch (med.repeat) {
  Repeat.weekdays => [
    for (final day in [...med.weekdays]..sort())
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1],
  ].join(', '),
  Repeat.interval => 'Every ${med.intervalDays} days',
  _ => med.repeat.label,
};
