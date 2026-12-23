import 'dart:convert';

import 'package:worldclock/core/core.dart';

import '../../data/mappers.dart';
import '../../domain/timing.dart';

/// Any number of countdowns running side by side.
class CountdownsCubit extends Cubit<List<Countdown>> {
  CountdownsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static List<Countdown> _restore(AppServices services) {
    final stored = services.preferences.getString(
      '${services.namespace}.countdowns',
    );
    return stored == null
        ? const []
        : (jsonDecode(stored) as List<dynamic>)
              .cast<Json>()
              .map(countdownFromJson)
              .toList();
  }

  void begin(String label, Duration total) => _save([
    Countdown(
      id: newId(),
      label: label,
      total: total,
      remaining: total,
    ).start(DateTime.now()),
    ...state,
  ]);

  void toggle(Countdown timer) {
    final now = DateTime.now();
    _replace(
      timer.isRunning && !timer.isDoneAt(now)
          ? timer.pause(now)
          : timer.restartIfDone(now).start(now),
    );
  }

  void addMinute(Countdown timer) => _replace(timer.addMinute(DateTime.now()));

  void restart(Countdown timer) => _replace(timer.restart());

  /// Stops a finished timer so it does not ring again.
  void settle(Countdown timer) => _replace(timer.pause(DateTime.now()));

  void remove(String id) =>
      _save(state.where((timer) => timer.id != id).toList());

  void _replace(Countdown timer) => _save([
    for (final current in state) current.id == timer.id ? timer : current,
  ]);

  void _save(List<Countdown> next) {
    emit(next);
    _services.preferences.setString(
      '${_services.namespace}.countdowns',
      jsonEncode(next.map(countdownToJson).toList()),
    );
  }
}

extension on Countdown {
  Countdown restartIfDone(DateTime now) => isDoneAt(now) ? restart() : this;
}
