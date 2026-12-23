import 'package:medimate/core/core.dart';

import '../../domain/care.dart';

class MedPrefs extends Equatable {
  const MedPrefs({
    this.personId = Person.selfId,
    this.graceMinutes = 60,
    this.refillDays = 7,
    this.use24Hours = true,
    this.alertsSeenAt,
  });

  /// Whose medication is on screen.
  final String personId;

  /// Minutes after the planned time before a dose counts as late.
  final int graceMinutes;

  /// Warn when the stock lasts this many days or fewer.
  final int refillDays;
  final bool use24Hours;
  final DateTime? alertsSeenAt;

  /// `08:30` or `8:30 AM`.
  String clock(int minutes) {
    final time = DateTime(2000, 1, 1, 0, minutes);
    return use24Hours ? Fmt.time(time) : Fmt.pattern('h:mm a', time);
  }

  String clockOf(DateTime at) => clock(at.hour * 60 + at.minute);

  @override
  List<Object?> get props => [
    personId,
    graceMinutes,
    refillDays,
    use24Hours,
    alertsSeenAt,
  ];
}

/// Product preferences, persisted on the device.
class PrefsCubit extends Cubit<MedPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static MedPrefs _read(AppServices services) {
    final store = services.preferences;
    String key(String name) => '${services.namespace}.$name';
    const defaults = MedPrefs();
    return MedPrefs(
      personId: store.getString(key('person')) ?? defaults.personId,
      graceMinutes: store.getInt(key('grace')) ?? defaults.graceMinutes,
      refillDays: store.getInt(key('refillDays')) ?? defaults.refillDays,
      use24Hours: store.getBool(key('use24Hours')) ?? defaults.use24Hours,
      alertsSeenAt: DateTime.tryParse(store.getString(key('alertsSeen')) ?? ''),
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void _refresh() => emit(_read(_services));

  void selectPerson(String id) {
    _services.preferences.setString(_key('person'), id);
    _refresh();
  }

  void setGrace(int minutes) {
    _services.preferences.setInt(_key('grace'), minutes);
    _refresh();
  }

  void setRefillDays(int days) {
    _services.preferences.setInt(_key('refillDays'), days);
    _refresh();
  }

  void setUse24Hours({required bool enabled}) {
    _services.preferences.setBool(_key('use24Hours'), enabled);
    _refresh();
  }

  void markAlertsSeen() {
    _services.preferences.setString(
      _key('alertsSeen'),
      DateTime.now().toIso8601String(),
    );
    _refresh();
  }
}
