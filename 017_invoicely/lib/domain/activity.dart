import 'package:invoicely/core/core.dart';

import 'invoice.dart';
import 'estimate.dart';

enum EventKind { created, sent, reminder, payment, overdue, voided, accepted }

/// Something that happened to a document.
class BillingEvent extends Equatable {
  const BillingEvent({
    required this.kind,
    required this.date,
    required this.clientId,
    this.invoiceId,
    this.estimateId,
    this.number = 0,
    this.amount = 0,
  });

  final EventKind kind;
  final DateTime date;
  final String clientId;
  final String? invoiceId;
  final String? estimateId;
  final int number;
  final double amount;

  @override
  List<Object?> get props => [
    kind,
    date,
    clientId,
    invoiceId,
    estimateId,
    number,
    amount,
  ];
}

/// Events of one invoice, newest first.
List<BillingEvent> invoiceEvents(InvoiceView view) {
  final invoice = view.invoice;
  BillingEvent event(EventKind kind, DateTime date, [double amount = 0]) =>
      BillingEvent(
        kind: kind,
        date: date,
        clientId: invoice.clientId,
        invoiceId: invoice.id,
        number: invoice.number,
        amount: amount,
      );
  return [
    if (invoice.isDraft) event(EventKind.created, invoice.issued, view.total),
    if (invoice.sentOn case final on?) event(EventKind.sent, on, view.total),
    for (final on in invoice.reminders)
      event(EventKind.reminder, on, view.balance),
    for (final p in view.payments) event(EventKind.payment, p.date, p.amount),
    if (view.status == InvoiceStatus.overdue)
      event(
        EventKind.overdue,
        DateTime(invoice.due.year, invoice.due.month, invoice.due.day + 1),
        view.balance,
      ),
    if (invoice.voidedOn case final on?) event(EventKind.voided, on),
  ]..sort((a, b) => b.date.compareTo(a.date));
}

/// Combined feed, newest first.
List<BillingEvent> activityFeed(
  List<InvoiceView> invoices,
  List<Estimate> estimates,
) => [
  for (final view in invoices) ...invoiceEvents(view),
  for (final e in estimates)
    if ((e.answer, e.answeredOn) case (EstimateStatus.accepted, final on?))
      BillingEvent(
        kind: EventKind.accepted,
        date: on,
        clientId: e.clientId,
        estimateId: e.id,
        number: e.number,
        amount: e.totals.total,
      ),
]..sort((a, b) => b.date.compareTo(a.date));
