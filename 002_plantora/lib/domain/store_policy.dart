import 'package:plantora/core/core.dart';

/// Commercial rules of the shop.
abstract final class StorePolicy {
  static const freeShippingFrom = 80.0;
  static const shippingFee = 7.5;
  static const promoCodes = {'GROW10': 0.10};

  /// Orders before this hour leave the greenhouse the same day.
  static const cutoffHour = 14;
  static const guarantee = Duration(days: 14);
}

/// Rounds an amount to whole cents.
double toCents(double amount) => (amount * 100).round() / 100;

/// Plants travel one night and never over a weekend, so they arrive from
/// Tuesday to Friday.
List<DateTime> deliveryDays(DateTime now, {int count = 8}) {
  final today = now.dateOnly;
  var dispatch = now.hour < StorePolicy.cutoffHour
      ? today
      : DateTime(today.year, today.month, today.day + 1);
  final days = <DateTime>[];
  while (days.length < count) {
    if (dispatch.weekday <= DateTime.thursday) {
      days.add(DateTime(dispatch.year, dispatch.month, dispatch.day + 1));
    }
    dispatch = DateTime(dispatch.year, dispatch.month, dispatch.day + 1);
  }
  return days;
}
