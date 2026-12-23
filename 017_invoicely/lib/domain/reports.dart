import 'package:invoicely/core/core.dart';

import 'client.dart';
import 'invoice.dart';
import 'money.dart';
import 'work.dart';

/// Money received and spent in one month.
class MonthResult {
  const MonthResult(this.month, this.income, this.costs);

  final DateTime month;
  final double income;
  final double costs;

  double get profit => roundCents(income - costs);
}

/// Cash results of the [count] months ending with [now], oldest first.
List<MonthResult> monthlyResults(
  List<Payment> payments,
  List<Expense> expenses,
  DateTime now, {
  int count = 6,
}) => [
  for (var ago = count - 1; ago >= 0; ago--)
    MonthResult(
      addMonths(now, -ago),
      sumMoney(
        payments
            .where((p) => monthOf(p.date) == addMonths(now, -ago))
            .map((p) => p.amount),
      ),
      sumMoney(
        expenses
            .where((e) => monthOf(e.date) == addMonths(now, -ago))
            .map((e) => e.amount),
      ),
    ),
];

enum AgeBand {
  current('Not due yet'),
  days30('1 to 30 days late'),
  days60('31 to 60 days late'),
  older('Over 60 days late');

  const AgeBand(this.label);

  final String label;

  static AgeBand of(int daysLate) => switch (daysLate) {
    <= 0 => current,
    <= 30 => days30,
    <= 60 => days60,
    _ => older,
  };
}

/// Outstanding balances grouped by how late they are.
Map<AgeBand, double> receivables(List<InvoiceView> invoices) => {
  for (final band in AgeBand.values)
    band: sumMoney(
      invoices
          .where((v) => v.status.isOpen && AgeBand.of(v.daysLate) == band)
          .map((v) => v.balance),
    ),
};

/// Tax contained in payments received from [from] up to, not including, [to].
/// A part payment contains the same share of tax as its invoice.
double taxCollected(List<InvoiceView> invoices, DateTime from, DateTime to) =>
    sumMoney(
      invoices
          .where((v) => v.total > 0)
          .expand(
            (v) => v.payments
                .where((p) => !p.date.isBefore(from) && p.date.isBefore(to))
                .map((p) => p.amount * v.invoice.totals.tax / v.total),
          ),
    );

/// First day of the quarter containing [date].
DateTime quarterStart(DateTime date) =>
    DateTime(date.year, (date.month - 1) ~/ 3 * 3 + 1);

/// Everything one client owes, paid and how fast.
class ClientSummary {
  ClientSummary(this.client, List<InvoiceView> all)
    : invoices = all.where((v) => v.invoice.clientId == client.id).toList()
        ..sort((a, b) => b.invoice.number.compareTo(a.invoice.number));

  final Client client;
  final List<InvoiceView> invoices;

  double get paid => sumMoney(invoices.map((v) => v.paid));

  double get outstanding =>
      sumMoney(invoices.where((v) => v.status.isOpen).map((v) => v.balance));

  bool get isLate => invoices.any((v) => v.status == InvoiceStatus.overdue);

  int? get averageDaysToPay {
    final days = invoices.map((v) => v.daysToPay).nonNulls.toList();
    if (days.isEmpty) return null;
    return (days.fold(0, (sum, d) => sum + d) / days.length).round();
  }
}

/// Spreadsheet export of all invoices.
String invoicesToCsv(
  List<InvoiceView> invoices, {
  required String Function(InvoiceView view) code,
  required String Function(String clientId) clientName,
}) {
  String cell(String v) =>
      v.contains(RegExp('[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
  String day(DateTime d) => Fmt.pattern('yyyy-MM-dd', d);
  return [
    'Invoice,Client,Issued,Due,Status,Total,Paid,Balance',
    for (final v in invoices)
      [
        code(v),
        cell(clientName(v.invoice.clientId)),
        day(v.invoice.issued),
        day(v.invoice.due),
        v.status.label,
        v.total.toStringAsFixed(2),
        v.paid.toStringAsFixed(2),
        v.balance.toStringAsFixed(2),
      ].join(','),
  ].join('\n');
}
