import 'package:invoicely/core/core.dart';

import '../domain/client.dart';
import '../domain/estimate.dart';
import '../domain/invoice.dart';
import '../domain/work.dart';
import 'cubits/business_cubit.dart';

/// Shortcuts to the user's records. `watch` variants belong in build methods,
/// everything else in callbacks.
extension Books on BuildContext {
  Business get business => watch<BusinessCubit>().state;

  Business get readBusiness => read<BusinessCubit>().state;

  String money(num value, {int decimals = 2}) =>
      business.money(value, decimals: decimals);

  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  List<InvoiceView> watchInvoices() {
    final payments = watchAll<Payment>();
    final now = DateTime.now();
    return [for (final i in watchAll<Invoice>()) InvoiceView(i, payments, now)];
  }

  Client? watchClient(String? id) =>
      watchAll<Client>().where((c) => c.id == id).firstOrNull;

  String companyOf(String? id) => watchClient(id)?.company ?? 'Removed client';

  int nextInvoiceNumber() =>
      nextNumber(store<Invoice>().items.map((i) => i.number));

  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  /// Removes [item] and offers to bring it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }

  /// Frees time, expenses and the estimate linked to an invoice, so they can be
  /// billed again.
  void releaseWork(String invoiceId) {
    final time = store<TimeEntry>();
    for (final t in time.items.where((t) => t.invoiceId == invoiceId)) {
      time.update(t.onInvoice(null));
    }
    final expenses = store<Expense>();
    for (final e in expenses.items.where((e) => e.invoiceId == invoiceId)) {
      expenses.update(e.onInvoice(null));
    }
    final estimates = store<Estimate>();
    for (final e in estimates.items.where((e) => e.invoiceId == invoiceId)) {
      estimates.update(e.detached());
    }
  }
}
