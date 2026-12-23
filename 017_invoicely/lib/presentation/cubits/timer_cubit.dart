import 'dart:convert';

import 'package:invoicely/core/core.dart';

/// Work being timed right now.
class RunningTimer extends Equatable {
  const RunningTimer({
    required this.clientId,
    required this.task,
    required this.startedAt,
  });

  final String clientId;
  final String task;
  final DateTime startedAt;

  @override
  List<Object?> get props => [clientId, task, startedAt];
}

/// One stopwatch that survives app restarts because only its start is stored.
class TimerCubit extends Cubit<RunningTimer?> {
  TimerCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.timer';

  static RunningTimer? _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    if (stored == null) return null;
    final json = jsonDecode(stored) as Json;
    return RunningTimer(
      clientId: json['clientId'] as String,
      task: json['task'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
    );
  }

  void start(String clientId, String task) {
    final timer = RunningTimer(
      clientId: clientId,
      task: task,
      startedAt: DateTime.now(),
    );
    emit(timer);
    _services.preferences.setString(
      _key(_services),
      jsonEncode({
        'clientId': clientId,
        'task': task,
        'startedAt': timer.startedAt.toIso8601String(),
      }),
    );
  }

  void clear() {
    emit(null);
    _services.preferences.remove(_key(_services));
  }
}
