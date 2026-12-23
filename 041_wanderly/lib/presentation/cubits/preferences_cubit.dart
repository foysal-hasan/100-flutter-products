import 'package:wanderly/core/core.dart';

class TravelPreferences extends Equatable {
  const TravelPreferences({
    this.currency = 'USD',
    this.reminderDays = 14,
    this.dayStart = 9,
    this.passportExpiry,
    this.readAlerts = const {},
  });

  /// Default for new trips, and the currency of the travel statistics.
  final String currency;

  /// How long before departure reminders appear.
  final int reminderDays;

  /// Hour at which suggested activity times begin.
  final int dayStart;
  final DateTime? passportExpiry;
  final Set<String> readAlerts;

  @override
  List<Object?> get props => [
    currency,
    reminderDays,
    dayStart,
    passportExpiry,
    readAlerts,
  ];
}

/// Persisted travel preferences and the read state of alerts.
class PreferencesCubit extends Cubit<TravelPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static TravelPreferences _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    return TravelPreferences(
      currency: p.getString('$n.currency') ?? 'USD',
      reminderDays: p.getInt('$n.reminderDays') ?? 14,
      dayStart: p.getInt('$n.dayStart') ?? 9,
      passportExpiry: DateTime.tryParse(p.getString('$n.passport') ?? ''),
      readAlerts: {...?p.getStringList('$n.readAlerts')},
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void setCurrency(String code) {
    _services.preferences.setString(_key('currency'), code);
    emit(_restore(_services));
  }

  void setReminderDays(int days) {
    _services.preferences.setInt(_key('reminderDays'), days);
    emit(_restore(_services));
  }

  void setDayStart(int hour) {
    _services.preferences.setInt(_key('dayStart'), hour);
    emit(_restore(_services));
  }

  void setPassportExpiry(DateTime? date) {
    final key = _key('passport');
    date == null
        ? _services.preferences.remove(key)
        : _services.preferences.setString(key, date.toIso8601String());
    emit(_restore(_services));
  }

  void markRead(Iterable<String> alertIds) {
    _services.preferences.setStringList(_key('readAlerts'), [
      ...{...state.readAlerts, ...alertIds},
    ]);
    emit(_restore(_services));
  }
}
