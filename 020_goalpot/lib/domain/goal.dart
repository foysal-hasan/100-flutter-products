import 'package:goalpot/core/core.dart';

import 'money.dart';

/// One thing the goal has to pay for.
class CostItem extends Equatable {
  const CostItem(this.name, this.amount, {this.paid = false});

  final String name;
  final double amount;
  final bool paid;

  CostItem toggled() => CostItem(name, amount, paid: !paid);

  @override
  List<Object?> get props => [name, amount, paid];
}

class Goal extends Entity {
  const Goal({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.target,
    required this.created,
    required this.deadline,
    this.note = '',
    this.costs = const [],
    this.members = const [],
    this.locked = false,
    this.priority = 0,
    this.finishedOn,
  });

  @override
  final String id;
  final String name;
  final String icon;
  final int color;
  final double target;
  final DateTime created;
  final DateTime deadline;
  final String note;
  final List<CostItem> costs;

  /// Names of people saving along, besides the user.
  final List<String> members;

  /// Asks before money is taken out ahead of the deadline.
  final bool locked;

  /// Lower comes first when money is shared out.
  final int priority;

  /// Set when the money was spent and the pot put away.
  final DateTime? finishedOn;

  bool get isActive => finishedOn == null;

  bool isLockedOn(DateTime now) =>
      locked && now.dateOnly.isBefore(deadline.dateOnly);

  Goal copyWith({
    List<CostItem>? costs,
    int? priority,
    DateTime? deadline,
    DateTime? Function()? finishedOn,
  }) => Goal(
    id: id,
    name: name,
    icon: icon,
    color: color,
    target: target,
    created: created,
    deadline: deadline ?? this.deadline,
    note: note,
    costs: costs ?? this.costs,
    members: members,
    locked: locked,
    priority: priority ?? this.priority,
    finishedOn: finishedOn == null ? this.finishedOn : finishedOn(),
  );

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    color,
    target,
    created,
    deadline,
    note,
    costs,
    members,
    locked,
    priority,
    finishedOn,
  ];
}

enum EntrySource {
  manual('By hand'),
  auto('Autosave'),
  roundUp('Round-up'),
  habit('Skipped treat'),
  move('Moved');

  const EntrySource(this.label);

  final String label;
}

/// A deposit (positive) or withdrawal (negative).
class Entry extends Entity {
  const Entry({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.date,
    this.source = EntrySource.manual,
    this.note = '',
    this.by = '',
    this.moveId,
  });

  @override
  final String id;
  final String goalId;
  final double amount;
  final DateTime date;
  final EntrySource source;
  final String note;

  /// Name of the member who paid in; empty for the user.
  final String by;

  /// Shared by both halves of a move between pots.
  final String? moveId;

  @override
  List<Object?> get props => [
    id,
    goalId,
    amount,
    date,
    source,
    note,
    by,
    moveId,
  ];
}

/// Savings position of a [goal], derived from its entries.
class GoalProgress {
  GoalProgress(this.goal, List<Entry> all, this.now)
    : entries = all.where((e) => e.goalId == goal.id).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  final Goal goal;
  final List<Entry> entries;
  final DateTime now;

  late final double saved = sumMoney(entries.map((e) => e.amount));

  double get ratio =>
      goal.target <= 0 ? 0 : (saved / goal.target).clamp(0.0, 1.0);

  double get remaining =>
      saved >= goal.target ? 0 : roundCents(goal.target - saved);

  bool get isComplete => remaining == 0;

  int get daysLeft => daysBetween(now, goal.deadline);

  /// Average saved per day since the goal began, over at least one week.
  double get dailyPace {
    final start = entries.isEmpty || goal.created.isBefore(entries.first.date)
        ? goal.created
        : entries.first.date;
    final days = daysBetween(start, now);
    return saved / (days < 7 ? 7 : days);
  }

  /// Completion date at the current pace; null when there is no progress or it
  /// is out of range.
  DateTime? get projected {
    if (isComplete) return now;
    if (dailyPace <= 0) return null;
    final days = (remaining / dailyPace).ceil();
    return days > 36500 ? null : DateTime(now.year, now.month, now.day + days);
  }

  bool get isOnTrack =>
      isComplete ||
      (projected != null &&
          !projected!.dateOnly.isAfter(goal.deadline.dateOnly));

  /// Monthly deposit needed to finish by the deadline.
  double get neededPerMonth {
    final months = daysLeft / 30.44;
    return roundCents(months <= 1 ? remaining : remaining / months);
  }

  /// Day the pot is full when [monthly] is added every month, first today.
  DateTime? doneWith(double monthly) {
    if (isComplete) return now;
    if (monthly <= 0) return null;
    final deposits = (remaining / monthly).ceil();
    if (deposits > 1200) return null;
    final month = addMonths(now, deposits - 1);
    final last = daysInMonth(month);
    return DateTime(month.year, month.month, now.day > last ? last : now.day);
  }

  /// Balance after each entry, starting from zero.
  List<double> get history {
    var balance = 0.0;
    return [
      0,
      for (final e in entries) balance = roundCents(balance + e.amount),
    ];
  }

  /// First day each quarter of the target was reached, by percentage.
  Map<int, DateTime> get milestones {
    final reached = <int, DateTime>{};
    var balance = 0.0;
    for (final e in entries) {
      balance = roundCents(balance + e.amount);
      for (final step in const [25, 50, 75, 100]) {
        if (goal.target > 0 && balance >= goal.target * step / 100) {
          reached.putIfAbsent(step, () => e.date);
        }
      }
    }
    return reached;
  }

  /// Net amount per contributor; the user has an empty name.
  Map<String, double> get byMember {
    final totals = <String, double>{};
    for (final e in entries) {
      totals.update(
        e.by,
        (sum) => roundCents(sum + e.amount),
        ifAbsent: () => e.amount,
      );
    }
    return totals;
  }

  /// Checks an amount taken out of or, for [isDeposit], put into the pot.
  String? validateAmount(double amount, {required bool isDeposit}) {
    if (amount <= 0) return 'Enter an amount above zero';
    if (!isDeposit && amount > saved) {
      return 'Only ${saved.toStringAsFixed(2)} is in this pot';
    }
    return null;
  }
}
