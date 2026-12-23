import 'package:calendo/core/core.dart';

import '../../domain/calendar_prefs.dart';

/// Persisted [CalendarPrefs].
class PrefsCubit extends Cubit<CalendarPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static CalendarPrefs _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    const base = CalendarPrefs();
    final reminder = p.getInt('$n.defaultReminder') ?? base.defaultReminder!;
    return CalendarPrefs(
      weekStart: p.getInt('$n.weekStart') ?? base.weekStart,
      use24h: p.getBool('$n.use24h') ?? base.use24h,
      defaultMinutes: p.getInt('$n.defaultMinutes') ?? base.defaultMinutes,
      defaultReminder: reminder < 0 ? null : reminder,
      workStart: p.getInt('$n.workStart') ?? base.workStart,
      workEnd: p.getInt('$n.workEnd') ?? base.workEnd,
      hideDeclined: p.getBool('$n.hideDeclined') ?? base.hideDeclined,
    );
  }

  void setWeekStart(int day) => _int('weekStart', day);
  void setUse24h(bool value) => _bool('use24h', value);
  void setDefaultMinutes(int minutes) => _int('defaultMinutes', minutes);
  void setDefaultReminder(int? minutes) =>
      _int('defaultReminder', minutes ?? -1);
  void setHideDeclined(bool value) => _bool('hideDeclined', value);

  /// Ignores ranges that end before they start.
  void setWorkHours(int start, int end) {
    if (start >= end) return;
    _services.preferences.setInt('${_services.namespace}.workStart', start);
    _int('workEnd', end);
  }

  void _int(String key, int value) {
    _services.preferences.setInt('${_services.namespace}.$key', value);
    emit(_restore(_services));
  }

  void _bool(String key, bool value) {
    _services.preferences.setBool('${_services.namespace}.$key', value);
    emit(_restore(_services));
  }
}
