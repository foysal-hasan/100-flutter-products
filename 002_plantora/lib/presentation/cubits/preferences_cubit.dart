import 'package:plantora/core/core.dart';

class GardenPreferences extends Equatable {
  const GardenPreferences({
    this.isSouthern = false,
    this.hasPets = true,
    this.lookAheadDays = 7,
    this.read = const {},
  });

  /// Flips the seasons used by the care schedule.
  final bool isSouthern;

  /// Warns about plants that are toxic to cats and dogs.
  final bool hasPets;

  /// Days of upcoming care shown on the home page.
  final int lookAheadDays;

  /// Ids of inbox messages already seen.
  final Set<String> read;

  GardenPreferences copyWith({
    bool? isSouthern,
    bool? hasPets,
    int? lookAheadDays,
    Set<String>? read,
  }) => GardenPreferences(
    isSouthern: isSouthern ?? this.isSouthern,
    hasPets: hasPets ?? this.hasPets,
    lookAheadDays: lookAheadDays ?? this.lookAheadDays,
    read: read ?? this.read,
  );

  @override
  List<Object?> get props => [isSouthern, hasPets, lookAheadDays, read];
}

/// Garden preferences kept on this device.
class PreferencesCubit extends Cubit<GardenPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  static GardenPreferences _restore(AppServices s) {
    const fallback = GardenPreferences();
    final stored = s.preferences;
    return GardenPreferences(
      isSouthern:
          stored.getBool('${s.namespace}.southern') ?? fallback.isSouthern,
      hasPets: stored.getBool('${s.namespace}.pets') ?? fallback.hasPets,
      lookAheadDays:
          stored.getInt('${s.namespace}.lookAhead') ?? fallback.lookAheadDays,
      read: {...?stored.getStringList('${s.namespace}.read')},
    );
  }

  void setSouthern({required bool isSouthern}) {
    _services.preferences.setBool(_key('southern'), isSouthern);
    emit(state.copyWith(isSouthern: isSouthern));
  }

  void setPets({required bool hasPets}) {
    _services.preferences.setBool(_key('pets'), hasPets);
    emit(state.copyWith(hasPets: hasPets));
  }

  void setLookAhead(int days) {
    _services.preferences.setInt(_key('lookAhead'), days);
    emit(state.copyWith(lookAheadDays: days));
  }

  void markRead(Iterable<String> ids) {
    final read = {...state.read, ...ids};
    if (read.length == state.read.length) return;
    _services.preferences.setStringList(_key('read'), read.toList());
    emit(state.copyWith(read: read));
  }
}
