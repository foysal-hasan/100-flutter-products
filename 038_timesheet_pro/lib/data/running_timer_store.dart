import 'package:timesheet_pro/core/core.dart';

import '../domain/time_entry.dart';

/// Remembers the running timer so it survives an app restart.
class RunningTimerStore {
  const RunningTimerStore(this._services);

  final AppServices _services;

  String get _key => '${_services.namespace}.runningTimer';

  RunningTimer? read() {
    final parts = _services.preferences.getStringList(_key);
    if (parts == null || parts.length < 2) return null;
    final startedAt = DateTime.tryParse(parts[1]);
    if (startedAt == null) return null;
    return RunningTimer(
      projectId: parts[0],
      startedAt: startedAt,
      task: parts.elementAtOrNull(2) ?? '',
      note: parts.elementAtOrNull(3) ?? '',
    );
  }

  void write(RunningTimer? timer) => timer == null
      ? _services.preferences.remove(_key)
      : _services.preferences.setStringList(_key, [
          timer.projectId,
          timer.startedAt.toIso8601String(),
          timer.task,
          timer.note,
        ]);
}
