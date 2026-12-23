import 'package:newswire/core/core.dart';

import '../../domain/alerts.dart';

class ReaderPreferences extends Equatable {
  const ReaderPreferences({
    this.textSize = 17,
    this.serifBody = false,
    this.showArtwork = true,
    this.weeklyGoal = 15,
    this.briefingSize = 5,
    this.alerts = const {
      AlertKind.breaking,
      AlertKind.reporter,
      AlertKind.keyword,
      AlertKind.live,
      AlertKind.reply,
    },
    this.recentSearches = const [],
    this.alertsSeenAt,
  });

  static const minTextSize = 14.0;
  static const maxTextSize = 26.0;

  final double textSize;
  final bool serifBody;

  /// Pictures in story lists.
  final bool showArtwork;

  /// Minutes per week.
  final int weeklyGoal;
  final int briefingSize;
  final Set<AlertKind> alerts;
  final List<String> recentSearches;
  final DateTime? alertsSeenAt;

  bool isUnseen(NewsAlert alert) =>
      alertsSeenAt == null || alert.at.isAfter(alertsSeenAt!);

  ReaderPreferences copyWith({
    double? textSize,
    bool? serifBody,
    bool? showArtwork,
    int? weeklyGoal,
    int? briefingSize,
    Set<AlertKind>? alerts,
    List<String>? recentSearches,
    DateTime? alertsSeenAt,
  }) => ReaderPreferences(
    textSize: textSize ?? this.textSize,
    serifBody: serifBody ?? this.serifBody,
    showArtwork: showArtwork ?? this.showArtwork,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    briefingSize: briefingSize ?? this.briefingSize,
    alerts: alerts ?? this.alerts,
    recentSearches: recentSearches ?? this.recentSearches,
    alertsSeenAt: alertsSeenAt ?? this.alertsSeenAt,
  );

  @override
  List<Object?> get props => [
    textSize,
    serifBody,
    showArtwork,
    weeklyGoal,
    briefingSize,
    alerts,
    recentSearches,
    alertsSeenAt,
  ];
}

/// Persisted reading, alert and search preferences.
class PreferencesCubit extends Cubit<ReaderPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static ReaderPreferences _restore(AppServices s) {
    final p = s.preferences;
    String key(String name) => '${s.namespace}.$name';
    const defaults = ReaderPreferences();
    final alerts = p.getStringList(key('alerts'));
    final seen = p.getString(key('alertsSeenAt'));
    return ReaderPreferences(
      textSize: p.getDouble(key('textSize')) ?? defaults.textSize,
      serifBody: p.getBool(key('serifBody')) ?? defaults.serifBody,
      showArtwork: p.getBool(key('showArtwork')) ?? defaults.showArtwork,
      weeklyGoal: p.getInt(key('weeklyGoal')) ?? defaults.weeklyGoal,
      briefingSize: p.getInt(key('briefingSize')) ?? defaults.briefingSize,
      alerts: alerts == null
          ? defaults.alerts
          : AlertKind.values.where((k) => alerts.contains(k.name)).toSet(),
      recentSearches: p.getStringList(key('recentSearches')) ?? const [],
      alertsSeenAt: seen == null ? null : DateTime.parse(seen),
    );
  }

  void setTextSize(double size) => _save(
    state.copyWith(
      textSize: size
          .clamp(ReaderPreferences.minTextSize, ReaderPreferences.maxTextSize)
          .toDouble(),
    ),
  );

  void setSerifBody(bool value) => _save(state.copyWith(serifBody: value));

  void setShowArtwork(bool value) => _save(state.copyWith(showArtwork: value));

  void setWeeklyGoal(int minutes) =>
      _save(state.copyWith(weeklyGoal: minutes.clamp(5, 120)));

  void setBriefingSize(int size) => _save(state.copyWith(briefingSize: size));

  void toggleAlert(AlertKind kind) => _save(
    state.copyWith(
      alerts: state.alerts.contains(kind)
          ? ({...state.alerts}..remove(kind))
          : {...state.alerts, kind},
    ),
  );

  void markAlertsSeen() => _save(state.copyWith(alertsSeenAt: DateTime.now()));

  /// Remembers the last six distinct searches.
  void rememberSearch(String text) {
    final query = text.trim();
    if (query.length < 2) return;
    _save(
      state.copyWith(
        recentSearches: [
          query,
          ...state.recentSearches.where(
            (s) => s.toLowerCase() != query.toLowerCase(),
          ),
        ].take(6).toList(),
      ),
    );
  }

  void clearSearches() => _save(state.copyWith(recentSearches: const []));

  void _save(ReaderPreferences next) {
    emit(next);
    final p = _services.preferences;
    String key(String name) => '${_services.namespace}.$name';
    p
      ..setDouble(key('textSize'), next.textSize)
      ..setBool(key('serifBody'), next.serifBody)
      ..setBool(key('showArtwork'), next.showArtwork)
      ..setInt(key('weeklyGoal'), next.weeklyGoal)
      ..setInt(key('briefingSize'), next.briefingSize)
      ..setStringList(key('alerts'), [for (final k in next.alerts) k.name])
      ..setStringList(key('recentSearches'), next.recentSearches);
    if (next.alertsSeenAt != null) {
      p.setString(key('alertsSeenAt'), next.alertsSeenAt!.toIso8601String());
    }
  }
}
