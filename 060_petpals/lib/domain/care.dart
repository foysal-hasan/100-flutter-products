import 'package:petpals/core/core.dart';

import 'pet.dart';

enum CareType {
  vaccine('Vaccine', Icons.vaccines_rounded, Color(0xFF2563EB)),
  medicine('Medicine', Icons.medication_rounded, Color(0xFFB91C1C)),
  checkup('Check-up', Icons.monitor_heart_rounded, Color(0xFF0F766E)),
  grooming('Grooming', Icons.content_cut_rounded, Color(0xFF9333EA)),
  food('Food', Icons.restaurant_rounded, Color(0xFFC2500A)),
  other('Other', Icons.pets_rounded, Color(0xFF57534E));

  const CareType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// Something that has to happen for a pet, once or again and again.
class CareTask extends Entity {
  const CareTask({
    required this.id,
    required this.petId,
    required this.type,
    required this.title,
    required this.due,
    this.everyDays = 0,
  });

  @override
  final String id;
  final String petId;
  final CareType type;
  final String title;
  final DateTime due;

  /// Zero when it happens once.
  final int everyDays;

  bool get repeats => everyDays > 0;

  CareTask copyWith({
    CareType? type,
    String? title,
    DateTime? due,
    int? everyDays,
  }) => CareTask(
    id: id,
    petId: petId,
    type: type ?? this.type,
    title: title ?? this.title,
    due: due ?? this.due,
    everyDays: everyDays ?? this.everyDays,
  );

  @override
  List<Object?> get props => [id, petId, type, title, due, everyDays];
}

/// Something that did happen: a finished task, a vet visit or a purchase.
class CareRecord extends Entity {
  const CareRecord({
    required this.id,
    required this.petId,
    required this.type,
    required this.title,
    required this.date,
    this.cost = 0,
    this.validUntil,
    this.note = '',
  });

  @override
  final String id;
  final String petId;
  final CareType type;
  final String title;
  final DateTime date;
  final double cost;

  /// For vaccines: protected until this day.
  final DateTime? validUntil;
  final String note;

  @override
  List<Object?> get props => [
    id,
    petId,
    type,
    title,
    date,
    cost,
    validUntil,
    note,
  ];
}

class WeighIn extends Entity {
  const WeighIn({
    required this.id,
    required this.petId,
    required this.kilos,
    required this.date,
  });

  @override
  final String id;
  final String petId;
  final double kilos;
  final DateTime date;

  @override
  List<Object?> get props => [id, petId, kilos, date];
}

/// Next due day after doing [task] on [doneAt]. Counting starts at the day it
/// was done, so a late dose moves the following one. Null for one-off tasks.
DateTime? nextDue(CareTask task, DateTime doneAt) => task.repeats
    ? DateTime(doneAt.year, doneAt.month, doneAt.day + task.everyDays)
    : null;

/// The record left behind by finishing [task].
CareRecord recordOf(
  CareTask task,
  String id,
  DateTime doneAt, {
  double cost = 0,
}) => CareRecord(
  id: id,
  petId: task.petId,
  type: task.type,
  title: task.title,
  date: doneAt,
  cost: cost,
  validUntil: task.type == CareType.vaccine ? nextDue(task, doneAt) : null,
);

enum DueGroup {
  overdue('Overdue'),
  today('Today'),
  week('This week'),
  later('Later');

  const DueGroup(this.label);

  final String label;

  static DueGroup of(DateTime due, DateTime now) {
    final days = due.dateOnly.difference(now.dateOnly).inDays;
    if (days < 0) return overdue;
    if (days == 0) return today;
    return days <= 7 ? week : later;
  }
}

String dueLabel(DateTime due, DateTime now) {
  final days = due.dateOnly.difference(now.dateOnly).inDays;
  return switch (days) {
    < -1 => '${-days} days overdue',
    -1 => '1 day overdue',
    0 => 'Today',
    1 => 'Tomorrow',
    _ => 'In $days days',
  };
}

enum WeightTrend { unknown, steady, gaining, losing }

/// Compares the newest weight with the one closest to a month earlier. Changes
/// below 3% are normal.
WeightTrend weightTrend(List<WeighIn> items) {
  if (items.length < 2) return WeightTrend.unknown;
  final sorted = items.toList()..sort((a, b) => b.date.compareTo(a.date));
  final latest = sorted.first;
  final reference = sorted
      .skip(1)
      .firstWhere(
        (w) => latest.date.difference(w.date).inDays >= 25,
        orElse: () => sorted.last,
      );
  if (reference.kilos <= 0) return WeightTrend.unknown;
  final change = (latest.kilos - reference.kilos) / reference.kilos;
  if (change.abs() < 0.03) return WeightTrend.steady;
  return change > 0 ? WeightTrend.gaining : WeightTrend.losing;
}

/// Costs per type inside the last [days] days, highest first.
List<({CareType type, double cost})> costsByType(
  Iterable<CareRecord> records,
  DateTime now, {
  int days = 365,
}) {
  final totals = <CareType, double>{};
  for (final r in records) {
    if (r.cost <= 0 || now.difference(r.date).inDays > days) continue;
    totals[r.type] = (totals[r.type] ?? 0) + r.cost;
  }
  return [
    for (final e in totals.entries)
      (type: e.key, cost: (e.value * 100).round() / 100),
  ]..sort((a, b) => b.cost.compareTo(a.cost));
}

/// Costs of the last [months] calendar months, oldest first.
List<({DateTime month, double cost})> costsByMonth(
  Iterable<CareRecord> records,
  DateTime now, {
  int months = 6,
}) => [
  for (var i = months - 1; i >= 0; i--)
    () {
      final month = DateTime(now.year, now.month - i);
      final cost = records
          .where(
            (r) => r.date.year == month.year && r.date.month == month.month,
          )
          .fold<double>(0, (sum, r) => sum + r.cost);
      return (month: month, cost: (cost * 100).round() / 100);
    }(),
];

/// First weeks of care for a pet that just moved in.
List<CareTask> welcomePlan(Pet pet, DateTime now, String Function() newId) {
  CareTask task(CareType type, String title, int inDays, [int every = 0]) =>
      CareTask(
        id: newId(),
        petId: pet.id,
        type: type,
        title: title,
        due: DateTime(now.year, now.month, now.day + inDays),
        everyDays: every,
      );
  return [
    task(CareType.checkup, 'First visit to your vet', 5),
    task(CareType.other, 'Register the microchip in your name', 2),
    if (pet.species != Species.rabbit)
      task(CareType.medicine, 'Flea and tick treatment', 14, 30),
    if (pet.species == Species.rabbit)
      task(CareType.grooming, 'Trim nails', 21, 42),
    task(CareType.vaccine, 'Yearly booster', 180, 365),
  ];
}

/// Plain-text record for a sitter or vet.
String passportText(Pet pet, List<CareRecord> records, DateTime now) {
  final vaccines = [
    for (final r in records)
      if (r.petId == pet.id && r.type == CareType.vaccine) r,
  ]..sort((a, b) => b.date.compareTo(a.date));
  return [
    '${pet.name}, ${pet.breed}, ${ageLabel(pet.born, now)}',
    if (pet.chip.isNotEmpty) 'Microchip: ${pet.chip}',
    'Allergies: ${pet.allergies.isEmpty ? 'none known' : pet.allergies}',
    if (pet.vet.isNotEmpty) 'Vet: ${pet.vet}',
    for (final v in vaccines)
      '${v.title}: ${Fmt.date(v.date)}'
          '${v.validUntil == null ? '' : ', valid until ${Fmt.date(v.validUntil!)}'}',
  ].join('\n');
}
