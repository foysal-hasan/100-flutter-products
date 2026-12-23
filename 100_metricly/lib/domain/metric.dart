import 'package:metricly/core/core.dart';

enum Channel {
  organic('Organic'),
  paid('Paid ads'),
  referral('Referral'),
  email('Email');

  const Channel(this.label);

  final String label;
}

enum Device {
  mobile('Mobile'),
  desktop('Desktop');

  const Device(this.label);

  final String label;
}

/// One day of shop results for one channel and device. Money is in cents.
class DailyStat extends Entity {
  const DailyStat({
    required this.id,
    required this.date,
    required this.channel,
    required this.device,
    required this.visitors,
    required this.productViews,
    required this.carts,
    required this.checkouts,
    required this.orders,
    required this.revenue,
    this.refunds = 0,
    this.adSpend = 0,
    this.newCustomers = 0,
  });

  @override
  final String id;
  final DateTime date;
  final Channel channel;
  final Device device;
  final int visitors;
  final int productViews;
  final int carts;
  final int checkouts;
  final int orders;
  final int revenue;
  final int refunds;
  final int adSpend;
  final int newCustomers;

  @override
  List<Object?> get props => [
    id,
    date,
    channel,
    device,
    visitors,
    productViews,
    carts,
    checkouts,
    orders,
    revenue,
    refunds,
    adSpend,
    newCustomers,
  ];
}

enum Metric {
  revenue('Revenue', 'Paid orders before refunds', Icons.payments_outlined),
  orders('Orders', 'Completed checkouts', Icons.shopping_bag_outlined),
  visitors('Visitors', 'Unique visitors a day', Icons.groups_outlined),
  conversion(
    'Conversion',
    'Orders divided by visitors',
    Icons.filter_alt_outlined,
  ),
  orderValue(
    'Order value',
    'Revenue divided by orders',
    Icons.receipt_long_outlined,
  ),
  newCustomers('New customers', 'First orders', Icons.person_add_alt_outlined),
  adSpend('Ad spend', 'Cost of paid ads', Icons.campaign_outlined),
  refundRate(
    'Refund rate',
    'Refunded share of revenue',
    Icons.assignment_return_outlined,
  );

  const Metric(this.label, this.meaning, this.icon);

  final String label;
  final String meaning;
  final IconData icon;

  /// Sums over days and channels; ratios must be recomputed instead.
  bool get isAdditive => switch (this) {
    conversion || orderValue || refundRate => false,
    _ => true,
  };

  /// A rise is bad news.
  bool get lowerIsBetter => this == adSpend || this == refundRate;

  bool get isMoney => this == revenue || this == orderValue || this == adSpend;

  bool get isPercent => this == conversion || this == refundRate;

  String format(double v) => isPercent
      ? Fmt.percent(v, decimals: 2)
      : isMoney
      ? Fmt.money(v / 100, decimals: this == orderValue ? 2 : 0)
      : Fmt.number(v);

  /// Compact form for axes and small cards.
  String short(double v) => isPercent
      ? Fmt.percent(v, decimals: 1)
      : isMoney
      ? v.abs() >= 100000
            ? '\$${Fmt.compact(v / 100)}'
            : Fmt.money(v / 100, decimals: 0)
      : Fmt.compact(v);
}

/// Value of [metric] over [stats]. Ratios are weighted, and 0 without a base.
double total(Iterable<DailyStat> stats, Metric metric) {
  double sum(int Function(DailyStat s) of) =>
      stats.fold(0, (total, s) => total + of(s));
  double ratio(double a, double b) => b == 0 ? 0 : a / b;
  return switch (metric) {
    Metric.revenue => sum((s) => s.revenue),
    Metric.orders => sum((s) => s.orders),
    Metric.visitors => sum((s) => s.visitors),
    Metric.newCustomers => sum((s) => s.newCustomers),
    Metric.adSpend => sum((s) => s.adSpend),
    Metric.conversion => ratio(sum((s) => s.orders), sum((s) => s.visitors)),
    Metric.orderValue => ratio(sum((s) => s.revenue), sum((s) => s.orders)),
    Metric.refundRate => ratio(sum((s) => s.refunds), sum((s) => s.revenue)),
  };
}

/// Relative change, or null when there is no baseline.
double? change(double current, double previous) =>
    previous == 0 ? null : (current - previous) / previous;

/// `+4.2%`, `-1.0%` or `new` without a baseline.
String changeText(double? change) => change == null
    ? 'new'
    : '${change >= 0 ? '+' : ''}${Fmt.percent(change, decimals: 1)}';
