import 'package:invoicely/core/core.dart';

import 'document.dart';
import 'money.dart';

enum InvoiceStatus {
  draft('Draft'),
  sent('Sent'),
  partial('Part paid'),
  overdue('Overdue'),
  paid('Paid'),
  voided('Void');

  const InvoiceStatus(this.label);

  final String label;

  bool get isOpen => this == sent || this == partial || this == overdue;
}

enum PaymentMethod {
  transfer('Bank transfer'),
  card('Card'),
  cash('Cash'),
  cheque('Cheque');

  const PaymentMethod(this.label);

  final String label;
}

class Payment extends Entity {
  const Payment({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.date,
    required this.method,
    this.reference = '',
  });

  @override
  final String id;
  final String invoiceId;
  final double amount;
  final DateTime date;
  final PaymentMethod method;
  final String reference;

  @override
  List<Object?> get props => [id, invoiceId, amount, date, method, reference];
}

/// The issued document. What was paid lives in [Payment] records; combine both
/// with [InvoiceView].
class Invoice extends Entity {
  const Invoice({
    required this.id,
    required this.number,
    required this.clientId,
    required this.totals,
    required this.issued,
    required this.due,
    this.sentOn,
    this.voidedOn,
    this.reminders = const [],
    this.note = '',
    this.estimateId,
    this.recurringId,
  });

  @override
  final String id;
  final int number;
  final String clientId;
  final Totals totals;
  final DateTime issued;
  final DateTime due;
  final DateTime? sentOn;
  final DateTime? voidedOn;

  /// When payment reminders were sent, oldest first.
  final List<DateTime> reminders;
  final String note;
  final String? estimateId;
  final String? recurringId;

  bool get isDraft => sentOn == null && voidedOn == null;

  /// Sending keeps the agreed number of days even when a draft waited.
  Invoice send(DateTime on) {
    final terms = daysBetween(issued, due);
    return copyWith(
      issued: on.dateOnly,
      due: DateTime(on.year, on.month, on.day + terms),
      sentOn: on,
    );
  }

  Invoice remind(DateTime on) => copyWith(reminders: [...reminders, on]);

  Invoice cancel(DateTime on) => copyWith(voidedOn: on);

  /// A fresh draft with the same lines and payment terms.
  Invoice duplicate({
    required String id,
    required int number,
    required DateTime on,
  }) => Invoice(
    id: id,
    number: number,
    clientId: clientId,
    totals: totals,
    issued: on.dateOnly,
    due: DateTime(on.year, on.month, on.day + daysBetween(issued, due)),
    note: note,
  );

  Invoice copyWith({
    DateTime? issued,
    DateTime? due,
    DateTime? sentOn,
    DateTime? voidedOn,
    List<DateTime>? reminders,
  }) => Invoice(
    id: id,
    number: number,
    clientId: clientId,
    totals: totals,
    issued: issued ?? this.issued,
    due: due ?? this.due,
    sentOn: sentOn ?? this.sentOn,
    voidedOn: voidedOn ?? this.voidedOn,
    reminders: reminders ?? this.reminders,
    note: note,
    estimateId: estimateId,
    recurringId: recurringId,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    clientId,
    totals,
    issued,
    due,
    sentOn,
    voidedOn,
    reminders,
    note,
    estimateId,
    recurringId,
  ];
}

/// An invoice with its payments on a given day.
class InvoiceView {
  InvoiceView(this.invoice, List<Payment> all, this.now)
    : payments = all.where((p) => p.invoiceId == invoice.id).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  final Invoice invoice;
  final List<Payment> payments;
  final DateTime now;

  double get total => invoice.totals.total;

  late final double paid = sumMoney(payments.map((p) => p.amount));

  /// Still owed; zero for void invoices.
  double get balance => invoice.voidedOn != null ? 0 : roundCents(total - paid);

  InvoiceStatus get status {
    if (invoice.voidedOn != null) return InvoiceStatus.voided;
    if (invoice.isDraft) return InvoiceStatus.draft;
    if (balance <= 0) return InvoiceStatus.paid;
    if (daysLate > 0) return InvoiceStatus.overdue;
    return paid > 0 ? InvoiceStatus.partial : InvoiceStatus.sent;
  }

  /// Days past the due date; negative while there is still time.
  int get daysLate => daysBetween(invoice.due, now);

  DateTime? get settledOn =>
      status == InvoiceStatus.paid ? payments.lastOrNull?.date : null;

  int? get daysToPay =>
      settledOn == null ? null : daysBetween(invoice.issued, settledOn!);

  bool get canEdit => invoice.isDraft;
  bool get canDelete => invoice.isDraft;
  bool get canVoid => status.isOpen && payments.isEmpty;

  /// One reminder a day is enough.
  bool get canRemind =>
      status.isOpen &&
      (invoice.reminders.isEmpty ||
          daysBetween(invoice.reminders.last, now) >= 1);

  String? validatePayment(double amount) {
    if (!status.isOpen) return 'This invoice cannot take payments';
    if (amount <= 0) return 'Enter an amount above zero';
    if (amount > balance) return 'Only ${balance.toStringAsFixed(2)} is owed';
    return null;
  }
}

int nextNumber(Iterable<int> used) =>
    used.fold<int>(0, (highest, n) => n > highest ? n : highest) + 1;

enum InvoiceSort {
  newest('Newest'),
  due('Due date'),
  amount('Amount'),
  client('Client');

  const InvoiceSort(this.label);

  final String label;
}

/// Filters by status and text (number or client), then sorts.
List<InvoiceView> findInvoices(
  List<InvoiceView> invoices, {
  required String Function(String clientId) clientName,
  String query = '',
  InvoiceStatus? status,
  InvoiceSort sort = InvoiceSort.newest,
}) {
  final needle = query.trim().toLowerCase();
  return invoices
      .where(
        (v) =>
            (status == null || v.status == status) &&
            (needle.isEmpty ||
                '${v.invoice.number}'.contains(needle) ||
                clientName(v.invoice.clientId).toLowerCase().contains(needle)),
      )
      .toList()
    ..sort(
      (a, b) => switch (sort) {
        InvoiceSort.newest => b.invoice.number.compareTo(a.invoice.number),
        InvoiceSort.due => a.invoice.due.compareTo(b.invoice.due),
        InvoiceSort.amount => b.total.compareTo(a.total),
        InvoiceSort.client => clientName(
          a.invoice.clientId,
        ).compareTo(clientName(b.invoice.clientId)),
      },
    );
}
