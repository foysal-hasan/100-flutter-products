import 'package:classmate/core/core.dart';

import '../../domain/planner_settings.dart';

class PlannerSettingsCubit extends Cubit<PlannerSettings> {
  PlannerSettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static PlannerSettings _restore(AppServices s) {
    const d = PlannerSettings();
    final p = s.preferences;
    final n = s.namespace;
    return PlannerSettings(
      sundayFirst: p.getBool('$n.sundayFirst') ?? d.sundayFirst,
      minimumAttendance: p.getInt('$n.minAttendance') ?? d.minimumAttendance,
      weeklyGoalHours: p.getInt('$n.goalHours') ?? d.weeklyGoalHours,
      focusMinutes: p.getInt('$n.focusMinutes') ?? d.focusMinutes,
      remindDays: p.getInt('$n.remindDays') ?? d.remindDays,
      targetGpa: p.getDouble('$n.targetGpa') ?? d.targetGpa,
    );
  }

  Future<void> save(PlannerSettings next) async {
    emit(next);
    final p = _services.preferences;
    final n = _services.namespace;
    await p.setBool('$n.sundayFirst', next.sundayFirst);
    await p.setInt('$n.minAttendance', next.minimumAttendance);
    await p.setInt('$n.goalHours', next.weeklyGoalHours);
    await p.setInt('$n.focusMinutes', next.focusMinutes);
    await p.setInt('$n.remindDays', next.remindDays);
    await p.setDouble('$n.targetGpa', next.targetGpa);
  }
}

/// Ids of inbox notices the student has opened or marked as read.
class ReadNoticesCubit extends Cubit<Set<String>> {
  ReadNoticesCubit(this._services)
    : super({...?_services.preferences.getStringList(_key(_services))});

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.readNotices';

  void markRead(Iterable<String> ids) {
    emit({...state, ...ids});
    _services.preferences.setStringList(_key(_services), state.toList());
  }
}
