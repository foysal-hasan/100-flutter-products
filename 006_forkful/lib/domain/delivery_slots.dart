import 'restaurant.dart';

/// Half-hour delivery slots inside opening hours, starting once the kitchen has
/// had time to cook, for today and tomorrow.
List<DateTime> deliverySlots(Restaurant restaurant, DateTime now) {
  final earliest = now.add(Duration(minutes: restaurant.minutes));
  final slots = <DateTime>[];
  var slot = DateTime(now.year, now.month, now.day, now.hour);
  final end = DateTime(now.year, now.month, now.day + 2);
  while (slot.isBefore(end)) {
    final kitchenStart = slot.subtract(Duration(minutes: restaurant.minutes));
    if (!slot.isBefore(earliest) &&
        restaurant.isOpenAt(kitchenStart) &&
        restaurant.isOpenAt(slot)) {
      slots.add(slot);
    }
    slot = slot.add(const Duration(minutes: 30));
  }
  return slots;
}
