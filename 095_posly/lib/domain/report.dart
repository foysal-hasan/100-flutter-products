import 'package:posly/core/core.dart';

import 'item.dart';
import 'sale.dart';

enum ReportRange {
  today('Today', 1),
  week('7 days', 7),
  month('30 days', 30);

  const ReportRange(this.label, this.days);

  final String label;
  final int days;
}

/// Figures for the sales of a period.
class SalesReport {
  SalesReport(Iterable<Sale> all, DateTime from, DateTime to)
    : sales = all
          .where((s) => !s.date.isBefore(from) && s.date.isBefore(to))
          .toList();

  /// The [range] ending with [now]'s day.
  factory SalesReport.of(ReportRange range, Iterable<Sale> all, DateTime now) =>
      SalesReport(
        all,
        DateTime(now.year, now.month, now.day - range.days + 1),
        DateTime(now.year, now.month, now.day + 1),
      );

  /// The equally long period before [range].
  factory SalesReport.before(
    ReportRange range,
    Iterable<Sale> all,
    DateTime now,
  ) => SalesReport(
    all,
    DateTime(now.year, now.month, now.day - range.days * 2 + 1),
    DateTime(now.year, now.month, now.day - range.days + 1),
  );

  final List<Sale> sales;

  int _sum(int Function(Sale s) of) => sales.fold(0, (sum, s) => sum + of(s));

  int get netCents => _sum((s) => s.netCents);
  int get refundCents => _sum((s) => s.refundedCents);
  int get tipCents => _sum((s) => s.tipCents);
  int get taxCents => _sum((s) => s.ticket.taxCents);
  int get discountCents =>
      _sum((s) => s.ticket.discountCents + s.ticket.rewardDiscountCents);
  int get averageCents => sales.isEmpty ? 0 : (netCents / sales.length).round();

  int totalFor(PaymentMethod method) => sales
      .expand((s) => s.payments)
      .where((p) => p.method == method)
      .fold(0, (sum, p) => sum + p.cents);

  /// Units and revenue before tax per item name, best seller first. Refunded
  /// units are left out.
  List<(String, int, int)> get topItems {
    final units = <String, int>{};
    final cents = <String, int>{};
    for (final sale in sales) {
      for (final line in sale.ticket.lines) {
        final kept = sale.refundableUnits(line);
        if (kept == 0) continue;
        units[line.name] = (units[line.name] ?? 0) + kept;
        cents[line.name] = (cents[line.name] ?? 0) + kept * line.unitCents;
      }
    }
    return [for (final e in units.entries) (e.key, e.value, cents[e.key]!)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// Revenue before discounts and tax per category, highest first.
  List<(String, int)> byCategory(Iterable<Item> items) {
    final category = {for (final i in items) i.id: i.category};
    final result = <String, int>{};
    for (final line in sales.expand((s) => s.ticket.lines)) {
      final name = category[line.itemId] ?? 'Other';
      result[name] = (result[name] ?? 0) + line.totalCents;
    }
    return [for (final e in result.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  List<(String, int, int)> get byStaff {
    final count = <String, int>{};
    final cents = <String, int>{};
    for (final s in sales) {
      count[s.staff] = (count[s.staff] ?? 0) + 1;
      cents[s.staff] = (cents[s.staff] ?? 0) + s.netCents;
    }
    return [for (final e in cents.entries) (e.key, count[e.key]!, e.value)]
      ..sort((a, b) => b.$3.compareTo(a.$3));
  }

  /// Net revenue per hour from the first to the last busy hour.
  List<(int, int)> get byHour {
    if (sales.isEmpty) return const [];
    final hours = <int, int>{};
    for (final s in sales) {
      hours[s.date.hour] = (hours[s.date.hour] ?? 0) + s.netCents;
    }
    final keys = hours.keys.toList()..sort();
    return [for (var h = keys.first; h <= keys.last; h++) (h, hours[h] ?? 0)];
  }

  /// Net revenue per day, oldest first.
  List<(DateTime, int)> byDay(DateTime now, int days) => [
    for (var back = days - 1; back >= 0; back--)
      () {
        final day = DateTime(now.year, now.month, now.day - back);
        return (
          day,
          sales
              .where((s) => s.date.isSameDay(day))
              .fold(0, (sum, s) => sum + s.netCents),
        );
      }(),
  ];
}

String salesCsv(Iterable<Sale> sales) => [
  'Number,Date,Staff,Items,Subtotal,Discount,Tax,Total,Tip,Refunded',
  for (final s in sales)
    [
      s.number,
      Fmt.pattern('yyyy-MM-dd HH:mm', s.date),
      s.staff.contains(',') ? '"${s.staff}"' : s.staff,
      s.ticket.itemCount,
      for (final cents in [
        s.ticket.subtotalCents,
        s.ticket.discountCents + s.ticket.rewardDiscountCents,
        s.ticket.taxCents,
        s.ticket.totalCents,
        s.tipCents,
        s.refundedCents,
      ])
        (cents / 100).toStringAsFixed(2),
    ].join(','),
].join('\n');
