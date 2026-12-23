import 'package:tuneloft/core/core.dart';

import '../../domain/equalizer.dart';

class PlayerPreferences extends Equatable {
  const PlayerPreferences({
    this.crossfade = 0,
    this.autoplay = true,
    this.lyricsInPlayer = true,
    this.equalizer = const Equalizer(),
    this.recentSearches = const [],
  });

  /// Seconds.
  final int crossfade;

  /// Continues with similar songs when the queue ends.
  final bool autoplay;
  final bool lyricsInPlayer;
  final Equalizer equalizer;
  final List<String> recentSearches;

  PlayerPreferences copyWith({
    int? crossfade,
    bool? autoplay,
    bool? lyricsInPlayer,
    Equalizer? equalizer,
    List<String>? recentSearches,
  }) => PlayerPreferences(
    crossfade: crossfade ?? this.crossfade,
    autoplay: autoplay ?? this.autoplay,
    lyricsInPlayer: lyricsInPlayer ?? this.lyricsInPlayer,
    equalizer: equalizer ?? this.equalizer,
    recentSearches: recentSearches ?? this.recentSearches,
  );

  @override
  List<Object?> get props => [
    crossfade,
    autoplay,
    lyricsInPlayer,
    equalizer,
    recentSearches,
  ];
}

/// Persisted sound and playback preferences.
class PreferencesCubit extends Cubit<PlayerPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static PlayerPreferences _restore(AppServices s) {
    final p = s.preferences;
    String key(String name) => '${s.namespace}.$name';
    const d = PlayerPreferences();
    final gains = p.getStringList(key('eq.gains'));
    return PlayerPreferences(
      crossfade: p.getInt(key('crossfade')) ?? d.crossfade,
      autoplay: p.getBool(key('autoplay')) ?? d.autoplay,
      lyricsInPlayer: p.getBool(key('lyrics')) ?? d.lyricsInPlayer,
      equalizer: gains == null
          ? d.equalizer
          : Equalizer(
              isOn: p.getBool(key('eq.on')) ?? false,
              preset: p.getString(key('eq.preset')) ?? Equalizer.custom,
              gains: gains.map(double.parse).toList(),
            ),
      recentSearches: p.getStringList(key('recentSearches')) ?? const [],
    );
  }

  void save(PlayerPreferences next) {
    emit(next);
    String key(String name) => '${_services.namespace}.$name';
    _services.preferences
      ..setInt(key('crossfade'), next.crossfade)
      ..setBool(key('autoplay'), next.autoplay)
      ..setBool(key('lyrics'), next.lyricsInPlayer)
      ..setBool(key('eq.on'), next.equalizer.isOn)
      ..setString(key('eq.preset'), next.equalizer.preset)
      ..setStringList(key('eq.gains'), [
        for (final gain in next.equalizer.gains) '$gain',
      ])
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
