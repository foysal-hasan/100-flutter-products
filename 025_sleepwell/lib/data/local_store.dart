import 'package:sleepwell/core/core.dart';

import '../domain/schedule.dart';

/// Device-only state: the sleep plan, the running session and read marks.
class LocalStore {
  const LocalStore(this._services);

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  SleepPlan readPlan() {
    final p = _services.preferences;
    const d = SleepPlan();
    return SleepPlan(
      goalMinutes: p.getInt(_key('goal')) ?? d.goalMinutes,
      workWake: p.getInt(_key('workWake')) ?? d.workWake,
      freeWake: p.getInt(_key('freeWake')) ?? d.freeWake,
      freeDays:
          p.getStringList(_key('freeDays'))?.map(int.parse).toSet() ??
          d.freeDays,
      repayDebt: p.getBool(_key('repayDebt')) ?? d.repayDebt,
    );
  }

  Future<void> writePlan(SleepPlan plan) async {
    final p = _services.preferences;
    await p.setInt(_key('goal'), plan.goalMinutes);
    await p.setInt(_key('workWake'), plan.workWake);
    await p.setInt(_key('freeWake'), plan.freeWake);
    await p.setStringList(_key('freeDays'), [
      for (final day in plan.freeDays) '$day',
    ]);
    await p.setBool(_key('repayDebt'), plan.repayDebt);
  }

  DateTime? readTime(String name) {
    final value = _services.preferences.getInt(_key(name));
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
  }

  Future<void> writeTime(String name, DateTime? time) async {
    if (time == null) {
      await _services.preferences.remove(_key(name));
    } else {
      await _services.preferences.setInt(
        _key(name),
        time.millisecondsSinceEpoch,
      );
    }
  }
}
