import 'package:invoicely/core/core.dart';

import 'document.dart';
import 'invoice.dart';

enum EstimateStatus {
  draft('Draft'),
  sent('Awaiting reply'),
  expired('Expired'),
  accepted('Accepted'),
  declined('Declined'),
  invoiced('Invoiced');

  const EstimateStatus(this.label);

  final String label;
}

class Estimate extends Entity {
  const Estimate({
    required this.id,
    required this.number,
    required this.clientId,
    required this.title,
    required this.totals,
    required this.issued,
    required this.validUntil,
    this.answer = EstimateStatus.draft,
    this.answeredOn,
    this.invoiceId,
    this.note = '',
  });

  @override
  final String id;
  final int number;
  final String clientId;
  final String title;
  final Totals totals;
  final DateTime issued;
  final DateTime validUntil;

  /// Stored state: draft, sent, accepted or declined.
  final EstimateStatus answer;
  final DateTime? answeredOn;
  final String? invoiceId;
  final String note;

  EstimateStatus statusOn(DateTime now) {
    if (invoiceId != null) return EstimateStatus.invoiced;
    if (answer == EstimateStatus.sent &&
        validUntil.dateOnly.isBefore(now.dateOnly)) {
      return EstimateStatus.expired;
    }
    return answer;
  }

  Estimate copyWith({
    EstimateStatus? answer,
    DateTime? validUntil,
    DateTime? answeredOn,
    String? invoiceId,
  }) => Estimate(
    id: id,
    number: number,
    clientId: clientId,
    title: title,
    totals: totals,
    issued: issued,
    validUntil: validUntil ?? this.validUntil,
    answer: answer ?? this.answer,
    answeredOn: answeredOn ?? this.answeredOn,
    invoiceId: invoiceId ?? this.invoiceId,
    note: note,
  );

  /// Forgets the created invoice, for example when that draft is deleted.
  Estimate detached() => Estimate(
    id: id,
    number: number,
    clientId: clientId,
    title: title,
    totals: totals,
    issued: issued,
    validUntil: validUntil,
    answer: answer,
    answeredOn: answeredOn,
    note: note,
  );

  /// Draft invoice for an accepted estimate.
  Invoice toInvoice({
    required String id,
    required int number,
    required int termDays,
    required DateTime on,
  }) => Invoice(
    id: id,
    number: number,
    clientId: clientId,
    totals: totals,
    issued: on.dateOnly,
    due: DateTime(on.year, on.month, on.day + termDays),
    note: note,
    estimateId: this.id,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    clientId,
    title,
    totals,
    issued,
    validUntil,
    answer,
    answeredOn,
    invoiceId,
    note,
  ];
}

/// Share of answered estimates that were accepted; null without answers.
double? winRate(List<Estimate> estimates) {
  final won = estimates
      .where((e) => e.answer == EstimateStatus.accepted)
      .length;
  final lost = estimates
      .where((e) => e.answer == EstimateStatus.declined)
      .length;
  return won + lost == 0 ? null : won / (won + lost);
}
