import 'dart:convert';

import 'package:comicverse/core/core.dart';

import '../../domain/longbox.dart';

/// Persisted reading and collecting preferences.
class ReaderPrefs extends Equatable {
  const ReaderPrefs({
    this.budgetCents = 3000,
    this.rightToLeft = false,
    this.hideSpoilers = true,
    this.defaultGrade = Grade.nearMint,
    this.dismissed = const {},
  });

  factory ReaderPrefs.fromJson(Json json) => ReaderPrefs(
    budgetCents: (json['budgetCents'] as num).toInt(),
    rightToLeft: json['rightToLeft'] as bool,
    hideSpoilers: json['hideSpoilers'] as bool,
    defaultGrade: Grade.values.byName(json['defaultGrade'] as String),
    dismissed: (json['dismissed'] as List<dynamic>).cast<String>().toSet(),
  );

  /// Monthly pull-list budget; zero turns the alert off.
  final int budgetCents;

  /// Manga reading direction.
  final bool rightToLeft;

  /// Conceals why an issue is a key until it has been read.
  final bool hideSpoilers;
  final Grade defaultGrade;

  /// Identifiers of alerts the user cleared.
  final Set<String> dismissed;

  Json toJson() => {
    'budgetCents': budgetCents,
    'rightToLeft': rightToLeft,
    'hideSpoilers': hideSpoilers,
    'defaultGrade': defaultGrade.name,
    'dismissed': dismissed.toList(),
  };

  ReaderPrefs copyWith({
    int? budgetCents,
    bool? rightToLeft,
    bool? hideSpoilers,
    Grade? defaultGrade,
    Set<String>? dismissed,
  }) => ReaderPrefs(
    budgetCents: budgetCents ?? this.budgetCents,
    rightToLeft: rightToLeft ?? this.rightToLeft,
    hideSpoilers: hideSpoilers ?? this.hideSpoilers,
    defaultGrade: defaultGrade ?? this.defaultGrade,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    budgetCents,
    rightToLeft,
    hideSpoilers,
    defaultGrade,
    dismissed,
  ];
}

class ReaderPrefsCubit extends Cubit<ReaderPrefs> {
  ReaderPrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.readerPrefs';

  static ReaderPrefs _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    return stored == null
        ? const ReaderPrefs()
        : ReaderPrefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(ReaderPrefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      _key(_services),
      jsonEncode(prefs.toJson()),
    );
  }

  void dismiss(Iterable<String> alerts) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...alerts}));

  void restore(String alert) =>
      save(state.copyWith(dismissed: {...state.dismissed}..remove(alert)));
}
