import 'package:stridemap/core/core.dart';

import '../../domain/units.dart';

class RunPrefs extends Equatable {
  const RunPrefs({
    this.unit = DistanceUnit.km,
    this.weeklyGoalKm = 30,
    this.firstDay = DateTime.monday,
    this.countdown = true,
    this.weightKg = 70,
    this.inboxSeenAt,
  });

  final DistanceUnit unit;
  final double weeklyGoalKm;

  /// [DateTime.monday] or [DateTime.sunday].
  final int firstDay;

  /// Counts down three seconds before a run starts.
  final bool countdown;

  /// Used for the calorie estimate only.
  final double weightKg;
  final DateTime? inboxSeenAt;

  @override
  List<Object?> get props => [
    unit,
    weeklyGoalKm,
    firstDay,
    countdown,
    weightKg,
    inboxSeenAt,
  ];
}

/// Product preferences, persisted on the device.
class PrefsCubit extends Cubit<RunPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static RunPrefs _read(AppServices services) {
    final store = services.preferences;
    String key(String name) => '${services.namespace}.$name';
    const defaults = RunPrefs();
    return RunPrefs(
      unit:
          DistanceUnit.values.asNameMap()[store.getString(key('unit'))] ??
          defaults.unit,
      weeklyGoalKm: store.getDouble(key('weeklyGoal')) ?? defaults.weeklyGoalKm,
      firstDay: store.getInt(key('firstDay')) ?? defaults.firstDay,
      countdown: store.getBool(key('countdown')) ?? defaults.countdown,
      weightKg: store.getDouble(key('weight')) ?? defaults.weightKg,
      inboxSeenAt: DateTime.tryParse(store.getString(key('inboxSeen')) ?? ''),
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void _refresh() => emit(_read(_services));

  void setUnit(DistanceUnit unit) {
    _services.preferences.setString(_key('unit'), unit.name);
    _refresh();
  }

  void setWeeklyGoal(double km) {
    _services.preferences.setDouble(_key('weeklyGoal'), km);
    _refresh();
  }

  void setFirstDay(int day) {
    _services.preferences.setInt(_key('firstDay'), day);
    _refresh();
  }

  void setCountdown({required bool enabled}) {
    _services.preferences.setBool(_key('countdown'), enabled);
    _refresh();
  }

  void setWeight(double kg) {
    _services.preferences.setDouble(_key('weight'), kg);
    _refresh();
  }

  void markInboxSeen() {
    _services.preferences.setString(
      _key('inboxSeen'),
      DateTime.now().toIso8601String(),
    );
    _refresh();
  }
}
