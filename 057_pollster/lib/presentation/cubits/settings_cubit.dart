import 'dart:convert';

import 'package:pollster/core/core.dart';

import '../../domain/poll.dart';

class PollSettings extends Equatable {
  const PollSettings({
    this.age,
    this.autoAdvance = false,
    this.hideVoted = true,
    this.runDays = 3,
    this.remindGuess = true,
    this.readNews = const {},
  });

  factory PollSettings.fromJson(Json j) => PollSettings(
    age: AgeBand.values.asNameMap()[j['age']],
    autoAdvance: j['autoAdvance'] as bool? ?? false,
    hideVoted: j['hideVoted'] as bool? ?? true,
    runDays: (j['runDays'] as num? ?? 3).toInt(),
    remindGuess: j['remindGuess'] as bool? ?? true,
    readNews: {...(j['readNews'] as List<dynamic>? ?? []).cast<String>()},
  );

  /// Shared anonymously with each vote; null keeps it private.
  final AgeBand? age;

  /// Moves the spotlight to the next poll after voting.
  final bool autoAdvance;

  /// Keeps polls answered earlier out of the spotlight.
  final bool hideVoted;

  /// Preselected duration of new polls.
  final int runDays;

  /// Offers the crowd guess before voting.
  final bool remindGuess;
  final Set<String> readNews;

  Json toJson() => {
    'age': age?.name,
    'autoAdvance': autoAdvance,
    'hideVoted': hideVoted,
    'runDays': runDays,
    'remindGuess': remindGuess,
    'readNews': readNews.toList(),
  };

  PollSettings copyWith({
    AgeBand? Function()? age,
    bool? autoAdvance,
    bool? hideVoted,
    int? runDays,
    bool? remindGuess,
    Set<String>? readNews,
  }) => PollSettings(
    age: age == null ? this.age : age(),
    autoAdvance: autoAdvance ?? this.autoAdvance,
    hideVoted: hideVoted ?? this.hideVoted,
    runDays: runDays ?? this.runDays,
    remindGuess: remindGuess ?? this.remindGuess,
    readNews: readNews ?? this.readNews,
  );

  @override
  List<Object?> get props => [
    age,
    autoAdvance,
    hideVoted,
    runDays,
    remindGuess,
    readNews,
  ];
}

/// Product preferences, stored on the device.
class SettingsCubit extends Cubit<PollSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.settings';

  static PollSettings _restore(AppServices s) {
    final stored = s.preferences.getString(_key(s));
    return stored == null
        ? const PollSettings()
        : PollSettings.fromJson(jsonDecode(stored) as Json);
  }

  void save(PollSettings next) {
    _services.preferences.setString(_key(_services), jsonEncode(next.toJson()));
    emit(next);
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNews: {...state.readNews, ...ids}));
}
