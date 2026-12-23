import 'package:budgetbee/core/core.dart';

import '../domain/alerts.dart';
import '../domain/bill.dart';
import '../domain/budget.dart';
import '../domain/envelope.dart';
import '../domain/money.dart';
import '../domain/spend.dart';
import 'cubits/prefs_cubit.dart';

/// Shortcuts from a widget to budget state. `watch` variants belong in build
/// methods, `read` variants in callbacks.
extension BudgetContext on BuildContext {
  String money(num value, {bool exact = true}) =>
      watch<PrefsCubit>().state.money(value, exact: exact);

  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  BudgetBook watchBook() => BudgetBook(
    envelopes: _ordered(watchAll<Envelope>()),
    spends: watchAll<Spend>(),
    assignments: watchAll<Assignment>(),
    moves: watchAll<Move>(),
    incomes: watchAll<Income>(),
  );

  BudgetBook readBook() => BudgetBook(
    envelopes: _ordered(store<Envelope>().items),
    spends: store<Spend>().items,
    assignments: store<Assignment>().items,
    moves: store<Move>().items,
    incomes: store<Income>().items,
  );

  List<BudgetAlert> watchAlerts() {
    final prefs = watch<PrefsCubit>().state;
    final now = DateTime.now();
    return budgetAlerts(
      watchBook().month(now),
      watchAll<Bill>(),
      now,
      lowAt: prefs.lowAt,
      dueSoonDays: prefs.dueSoonDays,
    );
  }

  /// Sets what [envelopeId] should have been assigned in [month] in total,
  /// keeping recorded moves intact.
  Future<bool> assign(String envelopeId, DateTime month, double total) {
    final book = readBook();
    final value = Assignment(
      envelopeId: envelopeId,
      month: month,
      amount: roundCents(total - book.netMoves(envelopeId, month)),
    );
    final cubit = store<Assignment>();
    return cubit.byId(value.id) == null
        ? cubit.add(value)
        : cubit.update(value);
  }

  /// Removes [item] and offers to bring it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}

List<Envelope> _ordered(List<Envelope> envelopes) =>
    [...envelopes]..sort((a, b) => a.position.compareTo(b.position));
