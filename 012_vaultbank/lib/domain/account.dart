import 'package:vaultbank/core/core.dart';

class Account extends Entity {
  const Account({
    required this.id,
    required this.name,
    required this.number,
    required this.balance,
  });

  @override
  final String id;
  final String name;
  final String number;
  final double balance;

  String get masked => '•••• ${number.substring(number.length - 4)}';

  Account copyWith({String? name, double? balance}) => Account(
    id: id,
    name: name ?? this.name,
    number: number,
    balance: balance ?? this.balance,
  );

  @override
  List<Object?> get props => [id, name, number, balance];
}

/// Money set aside inside the bank for one goal.
class Vault extends Entity {
  const Vault({
    required this.id,
    required this.name,
    required this.icon,
    required this.saved,
    required this.target,
    this.deadline,
    this.roundUpsFrom,
  });

  @override
  final String id;
  final String name;

  /// Key into the presentation icon set.
  final String icon;
  final double saved;
  final double target;
  final DateTime? deadline;

  /// Start of the purchases whose round-ups were not moved yet. Null when this
  /// vault does not collect round-ups.
  final DateTime? roundUpsFrom;

  bool get collectsRoundUps => roundUpsFrom != null;
  double get progress => target <= 0 ? 0 : (saved / target).clamp(0.0, 1.0);
  bool get isReached => saved >= target;

  /// Monthly amount that reaches the target in time, or null without a
  /// deadline or when it is reached.
  double? monthlyNeeded(DateTime now) {
    final end = deadline;
    if (end == null || isReached) return null;
    final months = (end.year - now.year) * 12 + end.month - now.month;
    final missing = target - saved;
    return ((missing / (months < 1 ? 1 : months)) * 100).ceil() / 100;
  }

  Vault copyWith({double? saved, DateTime? roundUpsFrom}) => Vault(
    id: id,
    name: name,
    icon: icon,
    saved: saved ?? this.saved,
    target: target,
    deadline: deadline,
    roundUpsFrom: roundUpsFrom ?? this.roundUpsFrom,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    saved,
    target,
    deadline,
    roundUpsFrom,
  ];
}
