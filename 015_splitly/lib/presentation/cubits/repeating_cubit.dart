import 'dart:async';

import 'package:splitly/core/core.dart';

import '../../domain/group.dart';

/// Adds repeating expenses that fell due since the last launch. The state
/// counts them.
class RepeatingCubit extends Cubit<int> {
  RepeatingCubit(this._expenses, this._repeating) : super(0) {
    _subscriptions = [
      _expenses.stream.listen((_) => _run()),
      _repeating.stream.listen((_) => _run()),
    ];
    _run();
  }

  final CollectionCubit<Expense> _expenses;
  final CollectionCubit<RepeatingExpense> _repeating;
  late final List<StreamSubscription<void>> _subscriptions;
  bool _busy = false;

  Future<void> _run() async {
    final isReady =
        _expenses.state.status == LoadStatus.ready &&
        _repeating.state.status == LoadStatus.ready;
    if (_busy || !isReady) return;
    _busy = true;
    final now = DateTime.now();
    var added = 0;
    for (final item in [..._repeating.items]) {
      var current = item;
      while (current.isDue(now)) {
        final expense = current.occurrence();
        if (_expenses.byId(expense.id) == null &&
            !await _expenses.add(expense)) {
          break;
        }
        current = current.advanced();
        if (!await _repeating.update(current)) break;
        added++;
      }
    }
    _busy = false;
    if (added > 0 && !isClosed) emit(state + added);
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
