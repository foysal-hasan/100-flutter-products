import 'package:fastwindow/core/core.dart';

import '../../domain/intake.dart';

class FastPrefs extends Equatable {
  const FastPrefs({
    this.waterGoal = 2000,
    this.waterUnit = WaterUnit.ml,
    this.showsSeconds = true,
    this.hasReadSafety = false,
    this.updatesSeenAt,
  });

  /// Daily goal in millilitres, chosen by the user.
  final int waterGoal;
  final WaterUnit waterUnit;

  /// Seconds on the running timer.
  final bool showsSeconds;

  /// The user confirmed the safety page before their first fast.
  final bool hasReadSafety;
  final DateTime? updatesSeenAt;

  @override
  List<Object?> get props => [
    waterGoal,
    waterUnit,
    showsSeconds,
    hasReadSafety,
    updatesSeenAt,
  ];
}

/// Product preferences, persisted on the device.
class PrefsCubit extends Cubit<FastPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static FastPrefs _read(AppServices services) {
    final store = services.preferences;
    String key(String name) => '${services.namespace}.$name';
    const defaults = FastPrefs();
    return FastPrefs(
      waterGoal: store.getInt(key('waterGoal')) ?? defaults.waterGoal,
      waterUnit:
          WaterUnit.values.asNameMap()[store.getString(key('waterUnit'))] ??
          defaults.waterUnit,
      showsSeconds: store.getBool(key('seconds')) ?? defaults.showsSeconds,
      hasReadSafety: store.getBool(key('safety')) ?? defaults.hasReadSafety,
      updatesSeenAt: DateTime.tryParse(
        store.getString(key('updatesSeen')) ?? '',
      ),
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void _refresh() => emit(_read(_services));

  void setWaterGoal(int ml) {
    _services.preferences.setInt(_key('waterGoal'), ml);
    _refresh();
  }

  void setWaterUnit(WaterUnit unit) {
    _services.preferences.setString(_key('waterUnit'), unit.name);
    _refresh();
  }

  void setShowsSeconds({required bool enabled}) {
    _services.preferences.setBool(_key('seconds'), enabled);
    _refresh();
  }

  void confirmSafety() {
    _services.preferences.setBool(_key('safety'), true);
    _refresh();
  }

  void markUpdatesSeen() {
    _services.preferences.setString(
      _key('updatesSeen'),
      DateTime.now().toIso8601String(),
    );
    _refresh();
  }
}
