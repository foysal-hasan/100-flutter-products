import 'package:timesheet_pro/core/core.dart' show DateOnly, Entity, Equatable;

import 'expense.dart';
import 'project.dart';
import 'time_entry.dart';

class InvoiceLine extends Equatable {
  const InvoiceLine({
    required this.label,
    required this.cents,
    this.seconds = 0,
    this.rateCents = 0,
  });

  final String label;

  /// Charged time after rounding. Zero for expenses.
  final int seconds;
  final int rateCents;
  final int cents;

  double get hours => seconds / 3600;

  @override
  List<Object?> get props => [label, seconds, rateCents, cents];
}

enum InvoiceStage { draft, sent, paid }

enum InvoiceStatus {
  draft('Draft'),
  sent('Sent'),
  overdue('Overdue'),
  paid('Paid');

  const InvoiceStatus(this.label);

  final String label;
}

class Invoice extends Entity {
  const Invoice({
    required this.id,
    required this.number,
    required this.clientId,
    required this.issued,
    required this.due,
    required this.lines,
    this.taxPercent = 0,
    this.stage = InvoiceStage.draft,
    this.paidOn,
    this.note = '',
  });

  @override
  final String id;
  final int number;
  final String clientId;
  final DateTime issued;
  final DateTime due;
  final List<InvoiceLine> lines;
  final double taxPercent;
  final InvoiceStage stage;
  final DateTime? paidOn;
  final String note;

  String get reference => 'INV-${number.toString().padLeft(4, '0')}';

  int get subtotalCents => lines.fold(0, (sum, l) => sum + l.cents);
  int get taxCents => (subtotalCents * taxPercent / 100).round();
  int get totalCents => subtotalCents + taxCents;

  /// An invoice is overdue from the day after its due date.
  InvoiceStatus status(DateTime now) => switch (stage) {
    InvoiceStage.draft => InvoiceStatus.draft,
    InvoiceStage.paid => InvoiceStatus.paid,
    InvoiceStage.sent =>
      now.dateOnly.isAfter(due.dateOnly)
          ? InvoiceStatus.overdue
          : InvoiceStatus.sent,
  };

  Invoice copyWith({InvoiceStage? stage, DateTime? paidOn}) => Invoice(
    id: id,
    number: number,
    clientId: clientId,
    issued: issued,
    due: due,
    lines: lines,
    taxPercent: taxPercent,
    stage: stage ?? this.stage,
    paidOn: paidOn ?? this.paidOn,
    note: note,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    clientId,
    issued,
    due,
    lines,
    taxPercent,
    stage,
    paidOn,
    note,
  ];
}

/// Unbilled work of one client that a new invoice can charge.
class BillableWork {
  BillableWork({
    required Client client,
    required List<Project> projects,
    required Iterable<TimeEntry> entries,
    required Iterable<Expense> expenses,
    DateTime? until,
  }) : projects = projects.where((p) => p.clientId == client.id).toList() {
    final billable = {
      for (final p in this.projects)
        if (p.isBillable) p.id,
    };
    final own = {for (final p in this.projects) p.id};
    bool inRange(DateTime d) => until == null || !d.dateOnly.isAfter(until);
    this.entries = entries
        .where(
          (e) =>
              e.billable &&
              !e.isInvoiced &&
              billable.contains(e.projectId) &&
              inRange(e.start),
        )
        .toList();
    this.expenses = expenses
        .where(
          (e) =>
              e.billable &&
              !e.isInvoiced &&
              own.contains(e.projectId) &&
              inRange(e.date),
        )
        .toList();
  }

  final List<Project> projects;
  late final List<TimeEntry> entries;
  late final List<Expense> expenses;

  bool get isEmpty => entries.isEmpty && expenses.isEmpty;

  /// One line per project and task, then one per expense.
  List<InvoiceLine> lines(Rounding rounding) {
    final seconds = <(Project, String), int>{};
    final cents = <(Project, String), int>{};
    for (final entry in entries) {
      final project = projects.firstWhere((p) => p.id == entry.projectId);
      final key = (project, entry.task);
      final charged = rounding.apply(entry.duration);
      seconds[key] = (seconds[key] ?? 0) + charged.inSeconds;
      cents[key] = (cents[key] ?? 0) + chargeCents(charged, project.rateCents);
    }
    return [
      for (final MapEntry(key: (project, task), value: total)
          in seconds.entries)
        InvoiceLine(
          label: task.isEmpty ? project.name : '${project.name}: $task',
          seconds: total,
          rateCents: project.rateCents,
          cents: cents[(project, task)]!,
        ),
      for (final e in expenses)
        InvoiceLine(label: e.description, cents: e.cents),
    ];
  }
}

int nextInvoiceNumber(Iterable<Invoice> invoices) =>
    invoices.fold(0, (highest, i) => i.number > highest ? i.number : highest) +
    1;

/// Totals over [invoices] by status, in cents.
Map<InvoiceStatus, int> invoiceTotals(
  Iterable<Invoice> invoices,
  DateTime now,
) {
  final totals = {for (final s in InvoiceStatus.values) s: 0};
  for (final invoice in invoices) {
    final status = invoice.status(now);
    totals[status] = totals[status]! + invoice.totalCents;
  }
  return totals;
}
