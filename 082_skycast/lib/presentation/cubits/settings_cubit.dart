import 'package:skycast/core/core.dart';

import '../../domain/units.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.units = const Units(),
    this.cityId,
    this.alertDays = 3,
    this.dismissed = const {},
  });

  final Units units;

  /// City shown on the forecast tabs.
  final String? cityId;

  /// How far ahead weather alerts look.
  final int alertDays;
  final Set<String> dismissed;

  SettingsState copyWith({
    Units? units,
    String? cityId,
    int? alertDays,
    Set<String>? dismissed,
  }) => SettingsState(
    units: units ?? this.units,
    cityId: cityId ?? this.cityId,
    alertDays: alertDays ?? this.alertDays,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [units, cityId, alertDays, dismissed];
}

/// Persists units, the selected city and alert preferences.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static SettingsState _restore(AppServices services) {
    final store = services.preferences;
    final n = services.namespace;
    return SettingsState(
      units: Units(
        fahrenheit: store.getBool('$n.fahrenheit') ?? false,
        wind:
            WindUnit.values.asNameMap()[store.getString('$n.wind')] ??
            WindUnit.kmh,
        inches: store.getBool('$n.inches') ?? false,
        twelveHour: store.getBool('$n.twelveHour') ?? false,
      ),
      cityId: store.getString('$n.city'),
      alertDays: store.getInt('$n.alertDays') ?? 3,
      dismissed: (store.getStringList('$n.dismissed') ?? const []).toSet(),
    );
  }

  void setUnits(Units units) {
    final n = _services.namespace;
    _services.preferences
      ..setBool('$n.fahrenheit', units.fahrenheit)
      ..setString('$n.wind', units.wind.name)
      ..setBool('$n.inches', units.inches)
      ..setBool('$n.twelveHour', units.twelveHour);
    emit(state.copyWith(units: units));
  }

  void selectCity(String id) {
    _services.preferences.setString('${_services.namespace}.city', id);
    emit(state.copyWith(cityId: id));
  }

  void setAlertDays(int days) {
    _services.preferences.setInt('${_services.namespace}.alertDays', days);
    emit(state.copyWith(alertDays: days));
  }

  void dismiss(String alertId) => _setDismissed({...state.dismissed, alertId});

  void restore(String alertId) =>
      _setDismissed({...state.dismissed}..remove(alertId));

  void _setDismissed(Set<String> ids) {
    _services.preferences.setStringList(
      '${_services.namespace}.dismissed',
      ids.toList(),
    );
    emit(state.copyWith(dismissed: ids));
  }
}
