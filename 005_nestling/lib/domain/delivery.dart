import 'package:nestling/core/core.dart';

import 'cart.dart';
import 'home_access.dart';

enum ServiceLevel {
  doorstep('To the door', 'You carry and build it yourself'),
  room('To the room', 'Two people carry it in and take the boxes back'),
  assembly('Built for you', 'Carried in, assembled and tidied up');

  const ServiceLevel(this.label, this.detail);

  final String label;
  final String detail;
}

enum DeliveryWindow {
  morning('8 to 12', 8, 12),
  midday('12 to 16', 12, 16),
  evening('16 to 20', 16, 20);

  const DeliveryWindow(this.label, this.start, this.end);

  final String label;
  final int start;
  final int end;
}

/// Commercial rules of the shop.
abstract final class StorePolicy {
  static const freeShippingFrom = 500.0;
  static const parcelFee = 19.0;
  static const vanFee = 49.0;
  static const parcelLimitKg = 25;
  static const roomFee = 39.0;

  /// Assembly is charged by the minute on top of [roomFee].
  static const assemblyPerMinute = 0.8;
  static const promoCodes = {'HOME10': 0.10};
}

/// Discount rate for [code], or null when the code is unknown.
double? promoRate(String code) =>
    StorePolicy.promoCodes[code.trim().toUpperCase()];

/// Everything an order costs, in whole cents.
class Quote {
  const Quote._({
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.service,
    required this.carrying,
  });

  factory Quote.of(
    List<CartLine> lines, {
    double discountRate = 0,
    ServiceLevel level = ServiceLevel.doorstep,
    HomeAccess? access,
  }) {
    final subtotal = toCents(lines.fold<double>(0, (s, l) => s + l.total));
    final discount = toCents(subtotal * discountRate.clamp(0, 1));
    final weight = totalWeight(lines);
    final isFree =
        lines.isEmpty || subtotal - discount >= StorePolicy.freeShippingFrom;
    return Quote._(
      subtotal: subtotal,
      discount: discount,
      shipping: isFree
          ? 0
          : weight <= StorePolicy.parcelLimitKg
          ? StorePolicy.parcelFee
          : StorePolicy.vanFee,
      service: serviceFee(lines, level),
      carrying: level == ServiceLevel.doorstep
          ? 0
          : access?.carryFee(weight) ?? 0,
    );
  }

  final double subtotal;
  final double discount;
  final double shipping;
  final double service;

  /// Extra crew for heavy orders on high floors.
  final double carrying;

  double get total =>
      toCents(subtotal - discount + shipping + service + carrying);
}

int totalWeight(List<CartLine> lines) =>
    lines.fold(0, (sum, line) => sum + line.weightKg * line.quantity);

int totalAssembly(List<CartLine> lines) =>
    lines.fold(0, (sum, line) => sum + line.assemblyMinutes * line.quantity);

double serviceFee(List<CartLine> lines, ServiceLevel level) => switch (level) {
  ServiceLevel.doorstep => 0,
  ServiceLevel.room => StorePolicy.roomFee,
  ServiceLevel.assembly =>
    StorePolicy.roomFee +
        (totalAssembly(lines) * StorePolicy.assemblyPerMinute).roundToDouble(),
};

/// Van capacity on one day. The id is the date as `yyyy-MM-dd`.
class DeliveryDay extends Entity {
  const DeliveryDay({required this.id, required this.fullWindows});

  static String idFor(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

  @override
  final String id;
  final Set<DeliveryWindow> fullWindows;

  @override
  List<Object?> get props => [id, fullWindows];
}

/// Free windows on [day]. No vans on Sundays, no Saturday evenings, and long
/// assemblies cannot start in the evening.
List<DeliveryWindow> freeWindows(
  DateTime day,
  List<DeliveryDay> calendar, {
  int assemblyMinutes = 0,
}) {
  if (day.weekday == DateTime.sunday) return const [];
  final id = DeliveryDay.idFor(day);
  final full =
      calendar.where((d) => d.id == id).firstOrNull?.fullWindows ?? const {};
  return [
    for (final window in DeliveryWindow.values)
      if (!full.contains(window) &&
          !(window == DeliveryWindow.evening &&
              (day.weekday == DateTime.saturday || assemblyMinutes > 180)))
        window,
  ];
}

/// Next [count] days with a free window, starting three days after the
/// slowest piece leaves the workshop.
List<DateTime> deliveryDays(
  DateTime now,
  List<DeliveryDay> calendar, {
  int leadDays = 0,
  int assemblyMinutes = 0,
  int count = 10,
}) {
  final days = <DateTime>[];
  for (var offset = leadDays + 3; days.length < count; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    if (freeWindows(
      day,
      calendar,
      assemblyMinutes: assemblyMinutes,
    ).isNotEmpty) {
      days.add(day);
    }
  }
  return days;
}
