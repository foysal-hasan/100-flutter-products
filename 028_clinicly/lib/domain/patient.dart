import 'package:clinicly/core/core.dart';

enum InsurancePlan {
  none('No insurance', 0),
  evergreen('Evergreen Basic', 0.6),
  bluepeak('Bluepeak Plus', 0.8),
  unity('Unity Family', 0.7);

  const InsurancePlan(this.label, this.coverage);

  final String label;

  /// Share of the price paid at doctors who accept the plan.
  final double coverage;
}

/// Someone visits are booked for. The account holder has the id `me`.
class Patient extends Entity {
  const Patient({
    required this.id,
    required this.name,
    required this.relation,
    required this.birthDate,
    this.plan = InsurancePlan.none,
    this.memberId = '',
    this.allergies = '',
    this.conditions = '',
  });

  static const selfId = 'me';

  @override
  final String id;
  final String name;
  final String relation;
  final DateTime birthDate;
  final InsurancePlan plan;
  final String memberId;
  final String allergies;
  final String conditions;

  bool get isSelf => id == selfId;

  int ageOn(DateTime day) {
    final hadBirthday =
        day.month > birthDate.month ||
        (day.month == birthDate.month && day.day >= birthDate.day);
    return day.year - birthDate.year - (hadBirthday ? 0 : 1);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    relation,
    birthDate,
    plan,
    memberId,
    allergies,
    conditions,
  ];
}
