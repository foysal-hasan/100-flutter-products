import 'package:posly/core/core.dart';

import 'sale.dart';
import 'ticket.dart';

class Customer extends Entity {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.points = 0,
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final String phone;
  final int points;

  /// Preferences or allergies.
  final String note;

  bool get hasReward => points >= rewardPoints;

  bool matches(String query) =>
      '$name $phone'.toLowerCase().contains(query.toLowerCase());

  /// Balance after paying [ticket]: the reward is spent, new points are added.
  Customer afterSale(Ticket ticket) => _with(
    points - (ticket.hasReward ? rewardPoints : 0) + ticket.earnedPoints,
  );

  /// Takes back points for refunded money, never below zero.
  Customer afterRefund(int refundCents, Ticket ticket) {
    if (ticket.totalCents == 0) return this;
    final share = (ticket.earnedPoints * refundCents / ticket.totalCents)
        .round();
    return _with((points - share).clamp(0, 1 << 30));
  }

  Customer _with(int points) =>
      Customer(id: id, name: name, phone: phone, points: points, note: note);

  @override
  List<Object?> get props => [id, name, phone, points, note];
}

class CustomerStats {
  CustomerStats(String customerId, Iterable<Sale> all)
    : sales = all.where((s) => s.ticket.customerId == customerId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  final List<Sale> sales;

  int get spentCents => sales.fold(0, (sum, s) => sum + s.netCents);
  DateTime? get lastVisit => sales.firstOrNull?.date;

  /// Item bought most often.
  String? get favourite {
    final units = <String, int>{};
    for (final line in sales.expand((s) => s.ticket.lines)) {
      units[line.name] = (units[line.name] ?? 0) + line.quantity;
    }
    if (units.isEmpty) return null;
    return units.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
}
