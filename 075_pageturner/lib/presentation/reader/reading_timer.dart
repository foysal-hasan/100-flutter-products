import 'package:pageturner/core/core.dart';

import '../../domain/habit.dart';

/// Times the open page and adds what counts to today's log. Pages that were
/// already read in this session earn nothing twice.
class ReadingTimer {
  ReadingTimer(this._days);

  final CollectionCubit<ReadingDay> _days;
  final _counted = <Object>{};
  final _watch = Stopwatch();
  Object? _page;
  int _words = 0;

  /// Call when a page appears; the previous one is credited.
  void show(Object page, int words) {
    if (page == _page) return;
    commit();
    _page = page;
    _words = words;
    _watch
      ..reset()
      ..start();
  }

  /// Credits the open page and stops until the next [show] or [resume].
  void commit() {
    final page = _page;
    _watch.stop();
    if (page == null || _counted.contains(page)) return;
    final credit = PageCredit.of(_watch.elapsed, _words);
    if (credit == PageCredit.none) return;
    _counted.add(page);
    final today = DateTime.now().dateOnly;
    final entry = _days.byId(ReadingDay.idFor(today));
    final base = entry ?? ReadingDay(date: today, seconds: 0, words: 0);
    entry == null
        ? _days.add(base.plus(credit))
        : _days.update(base.plus(credit));
  }

  void pause() => _watch.stop();

  void resume() => _watch.start();
}
