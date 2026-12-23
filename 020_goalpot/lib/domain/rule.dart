import 'dart:math' as math;

import 'package:goalpot/core/core.dart';

import 'goal.dart';
import 'money.dart';

enum RuleKind {
  schedule('Autosave', 'A fixed amount on fixed days'),
  roundUp('Round-ups', 'Spare change from what you buy'),
  habit('Skipped treat', 'Save what you did not spend');

  const RuleKind(this.label, this.hint);

  final String label;
  final String hint;
}

enum Cadence {
  weekly('Every week', 7, 52),
  fortnightly('Every 2 weeks', 14, 26),
  monthly('Every month', 0, 12);

  const Cadence(this.label, this.days, this.perYear);

  final String label;

  /// Fixed distance in days; zero follows the calendar month.
  final int days;
  final int perYear;
}

/// Puts money into a pot without the user typing an amount.
class SaveRule extends Entity {
  const SaveRule({
    required this.id,
    required this.goalId,
    required this.kind,
    required this.amount,
    this.label = '',
    this.cadence = Cadence.monthly,
    this.nextOn,
    this.anchorDay = 1,
    this.step = 0,
    this.multiplier = 1,
    this.paused = false,
  });

  @override
  final String id;
  final String goalId;
  final RuleKind kind;

  /// Amount per deposit; for round-ups, the unit to round up to.
  final double amount;
  final String label;
  final Cadence cadence;
  final DateTime? nextOn;

  /// Preferred day of the month, kept across short months.
  final int anchorDay;

  /// Added to the amount after every deposit, for savings ladders.
  final double step;

  /// Round-ups can be doubled or tripled.
  final int multiplier;
  final bool paused;

  /// Average contribution per month of a schedule at its current amount.
  double get monthly => kind == RuleKind.schedule && !paused
      ? roundCents(amount * cadence.perYear / 12)
      : 0;

  /// Spare change for a purchase of [price]; an exact amount gives nothing.
  double spareChange(double price) {
    final unit = (amount * 100).round();
    final cents = (price * 100).round();
    if (unit <= 0 || cents <= 0) return 0;
    final rest = cents % unit;
    return rest == 0 ? 0 : (unit - rest) * multiplier / 100;
  }

  DateTime _after(DateTime date) {
    if (cadence.days > 0) {
      return DateTime(date.year, date.month, date.day + cadence.days);
    }
    final month = addMonths(date, 1);
    return DateTime(
      month.year,
      month.month,
      math.min(anchorDay, daysInMonth(month)),
    );
  }

  SaveRule copyWith({DateTime? nextOn, double? amount, bool? paused}) =>
      SaveRule(
        id: id,
        goalId: goalId,
        kind: kind,
        amount: amount ?? this.amount,
        label: label,
        cadence: cadence,
        nextOn: nextOn ?? this.nextOn,
        anchorDay: anchorDay,
        step: step,
        multiplier: multiplier,
        paused: paused ?? this.paused,
      );

  /// Deposits due through [now] and the rule afterwards. The last deposit only
  /// tops the pot up; a full pot pauses the rule.
  ({List<Entry> entries, SaveRule rule}) run(GoalProgress pot, DateTime now) {
    var rule = this;
    final entries = <Entry>[];
    var room = pot.remaining;
    if (kind != RuleKind.schedule || nextOn == null) {
      return (entries: entries, rule: rule);
    }
    while (!rule.paused && !rule.nextOn!.dateOnly.isAfter(now.dateOnly)) {
      if (room <= 0 || !pot.goal.isActive) {
        rule = rule.copyWith(paused: true);
        break;
      }
      final on = rule.nextOn!;
      final amount = math.min(rule.amount, room);
      entries.add(
        Entry(
          // One deposit per rule and day, even if this runs twice.
          id: '$id-${on.year}-${on.month}-${on.day}',
          goalId: goalId,
          amount: amount,
          date: on,
          source: EntrySource.auto,
        ),
      );
      room = roundCents(room - amount);
      rule = rule.copyWith(
        nextOn: rule._after(on),
        amount: roundCents(rule.amount + step),
      );
    }
    return (entries: entries, rule: rule);
  }

  /// The next [count] deposits, for previews.
  List<(DateTime, double)> preview(int count) {
    var date = nextOn;
    var next = amount;
    if (date == null) return const [];
    return [
      for (var i = 0; i < count; i++)
        () {
          final item = (date!, next);
          date = _after(date!);
          next = roundCents(next + step);
          return item;
        }(),
    ];
  }

  @override
  List<Object?> get props => [
    id,
    goalId,
    kind,
    amount,
    label,
    cadence,
    nextOn,
    anchorDay,
    step,
    multiplier,
    paused,
  ];
}
