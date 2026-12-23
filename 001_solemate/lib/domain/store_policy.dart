/// Commercial rules of the shop.
abstract final class StorePolicy {
  static const freeShippingFrom = 150.0;
  static const promoCodes = {'SOLE15': 0.15, 'FIRSTPAIR': 0.10};
  static const returnWindow = Duration(days: 30);
}

/// Rounds an amount to whole cents.
double toCents(double amount) => (amount * 100).round() / 100;

enum DeliveryMethod {
  standard('Standard', '3 days', 9, 1),
  express('Express', '1 to 2 days', 19, 0.5);

  const DeliveryMethod(this.label, this.estimate, this.fee, this.pace);

  final String label;
  final String estimate;
  final double fee;

  /// Multiplies the time every delivery stage takes.
  final double pace;
}
