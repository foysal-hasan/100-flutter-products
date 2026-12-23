import 'dart:async';

import 'package:coinwise/core/core.dart';

import '../../domain/entry.dart';
import '../../domain/recurring.dart';

/// Records due occurrences of recurring rules. Rules marked automatic are
/// handled as soon as entries and rules have loaded; the state counts them.
class PostingCubit extends Cubit<int> {
  PostingCubit(this._entries, this._rules) : super(0) {
    _subscriptions = [
      _entries.stream.listen((_) => _autoPost()),
      _rules.stream.listen((_) => _autoPost()),
    ];
    _autoPost();
  }

  final CollectionCubit<Entry> _entries;
  final CollectionCubit<RecurringRule> _rules;
  late final List<StreamSubscription<void>> _subscriptions;
  bool _busy = false;

  Future<void> _autoPost() async {
    final ready =
        _entries.state.status == LoadStatus.ready &&
        _rules.state.status == LoadStatus.ready;
    if (_busy || !ready) return;
    _busy = true;
    final now = DateTime.now();
    var posted = 0;
    for (final rule in [..._rules.items]) {
      if (!rule.autoPost) continue;
      var current = rule;
      while (current.dueDates(now).isNotEmpty) {
        if (!await post(current)) break;
        current = current.advanced();
        posted++;
      }
    }
    _busy = false;
    if (posted > 0 && !isClosed) emit(state + posted);
  }

  /// Records the next occurrence of [rule] and moves its schedule on.
  Future<bool> post(RecurringRule rule) async {
    final entry = rule.entryFor(rule.nextDue);
    if (_entries.byId(entry.id) == null && !await _entries.add(entry)) {
      return false;
    }
    return _rules.update(rule.advanced());
  }

  Future<bool> skip(RecurringRule rule) => _rules.update(rule.advanced());

  /// Reverts [post] or [skip] of [rule] as it was before.
  Future<void> undo(RecurringRule rule) async {
    final id = rule.entryFor(rule.nextDue).id;
    if (_entries.byId(id) != null) await _entries.remove(id);
    await _rules.update(rule);
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
