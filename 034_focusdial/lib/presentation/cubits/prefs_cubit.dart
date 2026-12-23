import 'package:focusdial/core/core.dart';

class FocusPrefs extends Equatable {
  const FocusPrefs({
    this.dailyGoal = 120,
    this.autoBreaks = true,
    this.autoFocus = false,
    this.review = true,
    this.haptics = true,
  });

  /// Minutes of focus per day.
  final int dailyGoal;

  /// Start breaks, or the next focus round, without a tap.
  final bool autoBreaks;
  final bool autoFocus;

  /// Ask how it went after each round.
  final bool review;
  final bool haptics;

  FocusPrefs copyWith({
    int? dailyGoal,
    bool? autoBreaks,
    bool? autoFocus,
    bool? review,
    bool? haptics,
  }) => FocusPrefs(
    dailyGoal: dailyGoal ?? this.dailyGoal,
    autoBreaks: autoBreaks ?? this.autoBreaks,
    autoFocus: autoFocus ?? this.autoFocus,
    review: review ?? this.review,
    haptics: haptics ?? this.haptics,
  );

  @override
  List<Object?> get props => [
    dailyGoal,
    autoBreaks,
    autoFocus,
    review,
    haptics,
  ];
}

class PrefsCubit extends Cubit<FocusPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s, String name) =>
      '${s.namespace}.prefs.$name';

  static FocusPrefs _restore(AppServices s) {
    const defaults = FocusPrefs();
    final p = s.preferences;
    return FocusPrefs(
      dailyGoal: p.getInt(_key(s, 'goal')) ?? defaults.dailyGoal,
      autoBreaks: p.getBool(_key(s, 'autoBreaks')) ?? defaults.autoBreaks,
      autoFocus: p.getBool(_key(s, 'autoFocus')) ?? defaults.autoFocus,
      review: p.getBool(_key(s, 'review')) ?? defaults.review,
      haptics: p.getBool(_key(s, 'haptics')) ?? defaults.haptics,
    );
  }

  Future<void> save(FocusPrefs next) async {
    emit(next);
    final p = _services.preferences;
    await p.setInt(_key(_services, 'goal'), next.dailyGoal);
    await p.setBool(_key(_services, 'autoBreaks'), next.autoBreaks);
    await p.setBool(_key(_services, 'autoFocus'), next.autoFocus);
    await p.setBool(_key(_services, 'review'), next.review);
    await p.setBool(_key(_services, 'haptics'), next.haptics);
  }
}
