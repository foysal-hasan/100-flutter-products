import 'package:nestling/core/core.dart';

class HomePreferences extends Equatable {
  const HomePreferences({
    this.usesInches = false,
    this.snapsToWalls = true,
    this.warnsWalkways = true,
    this.read = const {},
  });

  final bool usesInches;

  /// Aligns pieces to walls and a grid in the room planner.
  final bool snapsToWalls;

  /// Reports gaps under 60 cm in the room planner.
  final bool warnsWalkways;

  /// Ids of inbox messages already seen.
  final Set<String> read;

  HomePreferences copyWith({
    bool? usesInches,
    bool? snapsToWalls,
    bool? warnsWalkways,
    Set<String>? read,
  }) => HomePreferences(
    usesInches: usesInches ?? this.usesInches,
    snapsToWalls: snapsToWalls ?? this.snapsToWalls,
    warnsWalkways: warnsWalkways ?? this.warnsWalkways,
    read: read ?? this.read,
  );

  String length(num centimetres) => usesInches
      ? '${(centimetres / 2.54).round()} in'
      : '${centimetres.round()} cm';

  /// Several lengths with one unit, for example `212 x 92 x 80 cm`.
  String size(List<int> centimetres) {
    final values = centimetres.map(
      (cm) => usesInches ? '${(cm / 2.54).round()}' : '$cm',
    );
    return '${values.join(' x ')} ${usesInches ? 'in' : 'cm'}';
  }

  @override
  List<Object?> get props => [usesInches, snapsToWalls, warnsWalkways, read];
}

/// Preferences kept on this device.
class PreferencesCubit extends Cubit<HomePreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  static HomePreferences _restore(AppServices s) {
    const fallback = HomePreferences();
    bool? flag(String name) => s.preferences.getBool('${s.namespace}.$name');
    return HomePreferences(
      usesInches: flag('inches') ?? fallback.usesInches,
      snapsToWalls: flag('snap') ?? fallback.snapsToWalls,
      warnsWalkways: flag('walkways') ?? fallback.warnsWalkways,
      read: {...?s.preferences.getStringList('${s.namespace}.read')},
    );
  }

  void setInches({required bool usesInches}) {
    _services.preferences.setBool(_key('inches'), usesInches);
    emit(state.copyWith(usesInches: usesInches));
  }

  void setSnapping({required bool isOn}) {
    _services.preferences.setBool(_key('snap'), isOn);
    emit(state.copyWith(snapsToWalls: isOn));
  }

  void setWalkways({required bool isOn}) {
    _services.preferences.setBool(_key('walkways'), isOn);
    emit(state.copyWith(warnsWalkways: isOn));
  }

  void markRead(Iterable<String> ids) {
    final read = {...state.read, ...ids};
    if (read.length == state.read.length) return;
    _services.preferences.setStringList(_key('read'), read.toList());
    emit(state.copyWith(read: read));
  }
}
