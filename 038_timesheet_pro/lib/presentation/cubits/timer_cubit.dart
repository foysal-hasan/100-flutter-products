import 'package:timesheet_pro/core/core.dart';

import '../../data/running_timer_store.dart';
import '../../domain/time_entry.dart';

class TimerCubit extends Cubit<RunningTimer?> {
  TimerCubit(this._store) : super(_store.read());

  final RunningTimerStore _store;

  void start(String projectId, {String task = '', String note = ''}) => update(
    RunningTimer(
      projectId: projectId,
      startedAt: DateTime.now(),
      task: task,
      note: note,
    ),
  );

  void update(RunningTimer timer) {
    _store.write(timer);
    emit(timer);
  }

  void discard() {
    _store.write(null);
    emit(null);
  }

  /// Stops the timer and returns the entries to log.
  List<TimeEntry> stop() {
    final entries = state?.finish(DateTime.now(), newId) ?? const [];
    discard();
    return entries;
  }
}
