import 'dart:convert';

import 'package:focusdial/core/core.dart';

import '../domain/timer.dart';
import 'mappers.dart';

/// Keeps the running timer on the device so that it survives a restart.
class TimerStore {
  const TimerStore(this._services);

  final AppServices _services;

  String get _key => '${_services.namespace}.timer';

  TimerState? read() {
    final stored = _services.preferences.getString(_key);
    return stored == null ? null : timerFromJson(jsonDecode(stored) as Json);
  }

  Future<void> write(TimerState state) =>
      _services.preferences.setString(_key, jsonEncode(timerToJson(state)));
}
