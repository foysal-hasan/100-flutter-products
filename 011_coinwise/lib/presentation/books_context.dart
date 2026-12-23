import 'package:coinwise/core/core.dart';

import '../domain/alerts.dart';
import '../domain/books.dart';
import '../domain/budget.dart';
import '../domain/category.dart';
import '../domain/entry.dart';
import '../domain/period.dart';
import '../domain/recurring.dart';
import '../domain/wallet.dart';
import 'cubits/period_cubit.dart';
import 'cubits/preferences_cubit.dart';

extension BooksContext on BuildContext {
  /// All collections, rebuilding the caller when any of them changes.
  Books watchBooks() => Books(
    entries: watch<CollectionCubit<Entry>>().items,
    categories: watch<CollectionCubit<Category>>().items,
    wallets: watch<CollectionCubit<Wallet>>().items,
    transfers: watch<CollectionCubit<Transfer>>().items,
    budgets: watch<CollectionCubit<Budget>>().items,
    rules: watch<CollectionCubit<RecurringRule>>().items,
  );

  Books readBooks() => Books(
    entries: read<CollectionCubit<Entry>>().items,
    categories: read<CollectionCubit<Category>>().items,
    wallets: read<CollectionCubit<Wallet>>().items,
    transfers: read<CollectionCubit<Transfer>>().items,
    budgets: read<CollectionCubit<Budget>>().items,
    rules: read<CollectionCubit<RecurringRule>>().items,
  );

  Preferences watchPreferences() => watch<PreferencesCubit>().state;

  /// Budget period selected in the month switcher.
  Period watchPeriod() => watchPreferences()
      .periodOf(DateTime.now())
      .shift(watch<PeriodCubit>().state);

  List<MoneyAlert> watchAlerts() {
    final prefs = watchPreferences();
    final now = DateTime.now();
    return buildAlerts(
      watchBooks(),
      now: now,
      period: prefs.periodOf(now),
      lowBalance: prefs.lowBalance,
      billNoticeDays: prefs.billNoticeDays,
    );
  }

  /// Snack bar offering to revert the last action. Survives closing the page.
  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}
