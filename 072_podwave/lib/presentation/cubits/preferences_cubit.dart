import 'package:podwave/core/core.dart';

class ListenerPreferences extends Equatable {
  const ListenerPreferences({
    this.defaultSpeed = 1,
    this.backSeconds = 10,
    this.forwardSeconds = 30,
    this.deleteWhenPlayed = true,
    this.storageLimit = 500,
    this.weeklyGoal = 180,
    this.recentSearches = const [],
  });

  final double defaultSpeed;
  final int backSeconds;
  final int forwardSeconds;

  /// Removes a download once its episode was played to the end.
  final bool deleteWhenPlayed;

  /// Megabytes.
  final int storageLimit;

  /// Minutes.
  final int weeklyGoal;
  final List<String> recentSearches;

  ListenerPreferences copyWith({
    double? defaultSpeed,
    int? backSeconds,
    int? forwardSeconds,
    bool? deleteWhenPlayed,
    int? storageLimit,
    int? weeklyGoal,
    List<String>? recentSearches,
  }) => ListenerPreferences(
    defaultSpeed: defaultSpeed ?? this.defaultSpeed,
    backSeconds: backSeconds ?? this.backSeconds,
    forwardSeconds: forwardSeconds ?? this.forwardSeconds,
    deleteWhenPlayed: deleteWhenPlayed ?? this.deleteWhenPlayed,
    storageLimit: storageLimit ?? this.storageLimit,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    recentSearches: recentSearches ?? this.recentSearches,
  );

  @override
  List<Object?> get props => [
    defaultSpeed,
    backSeconds,
    forwardSeconds,
    deleteWhenPlayed,
    storageLimit,
    weeklyGoal,
    recentSearches,
  ];
}

/// Persisted playback, download and goal preferences.
class PreferencesCubit extends Cubit<ListenerPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static ListenerPreferences _restore(AppServices s) {
    final p = s.preferences;
    String key(String name) => '${s.namespace}.$name';
    const d = ListenerPreferences();
    return ListenerPreferences(
      defaultSpeed: p.getDouble(key('speed')) ?? d.defaultSpeed,
      backSeconds: p.getInt(key('back')) ?? d.backSeconds,
      forwardSeconds: p.getInt(key('forward')) ?? d.forwardSeconds,
      deleteWhenPlayed: p.getBool(key('deletePlayed')) ?? d.deleteWhenPlayed,
      storageLimit: p.getInt(key('storageLimit')) ?? d.storageLimit,
      weeklyGoal: p.getInt(key('weeklyGoal')) ?? d.weeklyGoal,
      recentSearches: p.getStringList(key('recentSearches')) ?? const [],
    );
  }

  void save(ListenerPreferences next) {
    emit(next);
    String key(String name) => '${_services.namespace}.$name';
    _services.preferences
      ..setDouble(key('speed'), next.defaultSpeed)
      ..setInt(key('back'), next.backSeconds)
      ..setInt(key('forward'), next.forwardSeconds)
      ..setBool(key('deletePlayed'), next.deleteWhenPlayed)
      ..setInt(key('storageLimit'), next.storageLimit)
      ..setInt(key('weeklyGoal'), next.weeklyGoal)
      ..setStringList(key('recentSearches'), next.recentSearches);
  }

  /// Keeps the last five distinct searches.
  void rememberSearch(String text) {
    final query = text.trim();
    if (query.length < 2) return;
    save(
      state.copyWith(
        recentSearches: [
          query,
          ...state.recentSearches.where(
            (s) => s.toLowerCase() != query.toLowerCase(),
          ),
        ].take(5).toList(),
      ),
    );
  }
}
