import 'dart:convert';

import 'package:bookclub/core/core.dart';

class ReaderSettings extends Equatable {
  const ReaderSettings({
    this.yearGoal = 8,
    this.dailyPages = 20,
    this.spoilerGuard = true,
    this.planNudges = true,
    this.readNews = const {},
  });

  factory ReaderSettings.fromJson(Json j) => ReaderSettings(
    yearGoal: (j['yearGoal'] as num? ?? 8).toInt(),
    dailyPages: (j['dailyPages'] as num? ?? 20).toInt(),
    spoilerGuard: j['spoilerGuard'] as bool? ?? true,
    planNudges: j['planNudges'] as bool? ?? true,
    readNews: {...(j['readNews'] as List<dynamic>? ?? []).cast<String>()},
  );

  /// Books to finish this calendar year.
  final int yearGoal;
  final int dailyPages;

  /// Covers club posts written beyond the reader's page.
  final bool spoilerGuard;

  /// Lists missed reading-plan steps in the activity feed.
  final bool planNudges;
  final Set<String> readNews;

  Json toJson() => {
    'yearGoal': yearGoal,
    'dailyPages': dailyPages,
    'spoilerGuard': spoilerGuard,
    'planNudges': planNudges,
    'readNews': readNews.toList(),
  };

  ReaderSettings copyWith({
    int? yearGoal,
    int? dailyPages,
    bool? spoilerGuard,
    bool? planNudges,
    Set<String>? readNews,
  }) => ReaderSettings(
    yearGoal: yearGoal ?? this.yearGoal,
    dailyPages: dailyPages ?? this.dailyPages,
    spoilerGuard: spoilerGuard ?? this.spoilerGuard,
    planNudges: planNudges ?? this.planNudges,
    readNews: readNews ?? this.readNews,
  );

  @override
  List<Object?> get props => [
    yearGoal,
    dailyPages,
    spoilerGuard,
    planNudges,
    readNews,
  ];
}

/// Product preferences, stored on the device.
class SettingsCubit extends Cubit<ReaderSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.settings';

  static ReaderSettings _restore(AppServices s) {
    final stored = s.preferences.getString(_key(s));
    return stored == null
        ? const ReaderSettings()
        : ReaderSettings.fromJson(jsonDecode(stored) as Json);
  }

  void save(ReaderSettings next) {
    _services.preferences.setString(_key(_services), jsonEncode(next.toJson()));
    emit(next);
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNews: {...state.readNews, ...ids}));
}
