import 'package:timesheet_pro/core/core.dart' show Entity;

/// Money spent on a project.
class Expense extends Entity {
  const Expense({
    required this.id,
    required this.projectId,
    required this.date,
    required this.description,
    required this.cents,
    this.billable = true,
    this.invoiceId = '',
  });

  @override
  final String id;
  final String projectId;
  final DateTime date;
  final String description;
  final int cents;

  /// Passed on to the client.
  final bool billable;
  final String invoiceId;

  bool get isInvoiced => invoiceId.isNotEmpty;

  Expense copyWith({String? invoiceId}) => Expense(
    id: id,
    projectId: projectId,
    date: date,
    description: description,
    cents: cents,
    billable: billable,
    invoiceId: invoiceId ?? this.invoiceId,
  );

  @override
  List<Object?> get props => [
    id,
    projectId,
    date,
    description,
    cents,
    billable,
    invoiceId,
  ];
}
