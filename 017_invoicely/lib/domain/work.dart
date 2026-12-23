import 'package:invoicely/core/core.dart';

import 'document.dart';
import 'money.dart';

/// Hours worked for a client.
class TimeEntry extends Entity {
  const TimeEntry({
    required this.id,
    required this.clientId,
    required this.task,
    required this.minutes,
    required this.rate,
    required this.date,
    this.billable = true,
    this.invoiceId,
  });

  @override
  final String id;
  final String clientId;
  final String task;
  final int minutes;
  final double rate;
  final DateTime date;
  final bool billable;

  /// Set once the hours are on an invoice.
  final String? invoiceId;

  bool get isUnbilled => billable && invoiceId == null;

  /// Hours as printed on invoices, so an entry is worth exactly its line.
  double get hours => billedHours(minutes);

  double get amount => billable ? roundCents(hours * rate) : 0;

  TimeEntry onInvoice(String? invoiceId) => TimeEntry(
    id: id,
    clientId: clientId,
    task: task,
    minutes: minutes,
    rate: rate,
    date: date,
    billable: billable,
    invoiceId: invoiceId,
  );

  @override
  List<Object?> get props => [
    id,
    clientId,
    task,
    minutes,
    rate,
    date,
    billable,
    invoiceId,
  ];
}

enum ExpenseCategory {
  software('Software', 0xFF2563EB),
  travel('Travel', 0xFFEA580C),
  materials('Materials', 0xFF0F9F6E),
  subcontractor('Subcontractor', 0xFF7C3AED),
  office('Office', 0xFF64748B);

  const ExpenseCategory(this.label, this.color);

  final String label;
  final int color;
}

class Expense extends Entity {
  const Expense({
    required this.id,
    required this.vendor,
    required this.category,
    required this.amount,
    required this.date,
    this.clientId,
    this.invoiceId,
  });

  @override
  final String id;
  final String vendor;
  final ExpenseCategory category;
  final double amount;
  final DateTime date;

  /// Client who reimburses the cost; null for the business's own costs.
  final String? clientId;
  final String? invoiceId;

  bool get isUnbilled => clientId != null && invoiceId == null;

  Expense onInvoice(String? invoiceId) => Expense(
    id: id,
    vendor: vendor,
    category: category,
    amount: amount,
    date: date,
    clientId: clientId,
    invoiceId: invoiceId,
  );

  @override
  List<Object?> get props => [
    id,
    vendor,
    category,
    amount,
    date,
    clientId,
    invoiceId,
  ];
}

/// Turns unbilled work into invoice lines. Time for the same task and rate is
/// combined; expenses are passed on at cost and untaxed.
List<LineItem> billWork(List<TimeEntry> time, List<Expense> expenses) {
  final hours = <(String, double), double>{};
  for (final t in time.where((t) => t.isUnbilled)) {
    hours.update(
      (t.task, t.rate),
      (sum) => roundCents(sum + t.hours),
      ifAbsent: () => t.hours,
    );
  }
  return [
    for (final MapEntry(key: (task, rate), :value) in hours.entries)
      LineItem(description: task, quantity: value, rate: rate),
    for (final e in expenses.where((e) => e.isUnbilled))
      LineItem(
        description: '${e.vendor} (${e.category.label.toLowerCase()})',
        quantity: 1,
        rate: e.amount,
        taxable: false,
      ),
  ];
}

double billedHours(int minutes) => roundCents(minutes / 60);

/// `1h 05m`
String formatMinutes(int minutes) => minutes < 60
    ? '${minutes}m'
    : '${minutes ~/ 60}h ${(minutes % 60).toString().padLeft(2, '0')}m';

/// Accepts `1:30`, `1.5` (hours) or `90m`; null when unreadable or out of the
/// range of one day.
int? parseDuration(String text) {
  final value = text.trim().toLowerCase();
  final clock = RegExp(r'^(\d{1,2}):([0-5]\d)$').firstMatch(value);
  final minutes = clock != null
      ? int.parse(clock[1]!) * 60 + int.parse(clock[2]!)
      : value.endsWith('m')
      ? int.tryParse(value.substring(0, value.length - 1).trim())
      : switch (double.tryParse(value.replaceAll('h', ''))) {
          final hours? when hours.isFinite => (hours * 60).round(),
          _ => null,
        };
  return minutes == null || minutes <= 0 || minutes > 1440 ? null : minutes;
}
