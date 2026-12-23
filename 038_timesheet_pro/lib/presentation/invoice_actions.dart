import 'package:timesheet_pro/core/core.dart';

import '../domain/expense.dart';
import '../domain/invoice.dart';
import '../domain/time_entry.dart';

/// Saves [invoice] and marks [work] as charged. Stops at the first failure so
/// that nothing is charged twice.
Future<bool> issueInvoice(
  BuildContext context,
  Invoice invoice,
  BillableWork work,
) async {
  final invoices = context.read<CollectionCubit<Invoice>>();
  final entries = context.read<CollectionCubit<TimeEntry>>();
  final expenses = context.read<CollectionCubit<Expense>>();
  if (!await invoices.add(invoice)) return false;
  for (final e in work.entries) {
    if (!await entries.update(e.copyWith(invoiceId: invoice.id))) return false;
  }
  for (final e in work.expenses) {
    if (!await expenses.update(e.copyWith(invoiceId: invoice.id))) return false;
  }
  return true;
}

/// Deletes [invoice] and makes its time and expenses billable again.
Future<void> voidInvoice(BuildContext context, Invoice invoice) async {
  final invoices = context.read<CollectionCubit<Invoice>>();
  final entries = context.read<CollectionCubit<TimeEntry>>();
  final expenses = context.read<CollectionCubit<Expense>>();
  for (final e
      in entries.items.where((e) => e.invoiceId == invoice.id).toList()) {
    if (!await entries.update(e.copyWith(invoiceId: ''))) return;
  }
  for (final e
      in expenses.items.where((e) => e.invoiceId == invoice.id).toList()) {
    if (!await expenses.update(e.copyWith(invoiceId: ''))) return;
  }
  await invoices.remove(invoice.id);
}
