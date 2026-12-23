import 'package:budgetbee/core/core.dart';

import 'money.dart';

enum EnvelopeGroup {
  essentials('Essentials', 'Bills and basics you cannot skip'),
  lifestyle('Lifestyle', 'Everyday choices'),
  savings('Savings', 'Money for later');

  const EnvelopeGroup(this.label, this.hint);

  final String label;
  final String hint;
}

/// A pot of money set aside for one purpose.
class Envelope extends Entity {
  const Envelope({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.limit,
    this.group = EnvelopeGroup.essentials,
    this.rollover = true,
    this.archived = false,
    this.goal,
    this.position = 0,
  });

  @override
  final String id;
  final String name;
  final String icon;
  final int color;

  /// Amount planned for a normal month.
  final double limit;
  final EnvelopeGroup group;

  /// Whether unspent money stays in the envelope next month.
  final bool rollover;
  final bool archived;

  /// Optional balance to save up to.
  final double? goal;
  final int position;

  Envelope copyWith({bool? archived, int? position}) => Envelope(
    id: id,
    name: name,
    icon: icon,
    color: color,
    limit: limit,
    group: group,
    rollover: rollover,
    archived: archived ?? this.archived,
    goal: goal,
    position: position ?? this.position,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    color,
    limit,
    group,
    rollover,
    archived,
    goal,
    position,
  ];
}

/// Money given to an envelope for one month.
class Assignment extends Entity {
  Assignment({
    required this.envelopeId,
    required DateTime month,
    required this.amount,
  }) : month = monthOf(month);

  final String envelopeId;
  final DateTime month;
  final double amount;

  @override
  String get id => idFor(envelopeId, month);

  static String idFor(String envelopeId, DateTime month) =>
      '$envelopeId-${month.year}-${month.month}';

  @override
  List<Object?> get props => [envelopeId, month, amount];
}

/// Money moved between two envelopes after it was assigned.
class Move extends Entity {
  const Move({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
  });

  @override
  final String id;
  final String fromId;
  final String toId;
  final double amount;
  final DateTime date;

  @override
  List<Object?> get props => [id, fromId, toId, amount, date];
}

class Income extends Entity {
  const Income({
    required this.id,
    required this.source,
    required this.amount,
    required this.date,
  });

  @override
  final String id;
  final String source;
  final double amount;
  final DateTime date;

  @override
  List<Object?> get props => [id, source, amount, date];
}
