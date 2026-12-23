import 'package:lingoleap/core/core.dart';

/// Study preferences, stored on the device.
class StudyPrefs extends Equatable {
  const StudyPrefs({
    this.dailyGoal = 20,
    this.strictAccents = false,
    this.typing = true,
    this.reviewSize = 10,
  });

  /// XP per day.
  final int dailyGoal;
  final bool strictAccents;
  final bool typing;

  /// Words per practice session.
  final int reviewSize;

  @override
  List<Object?> get props => [dailyGoal, strictAccents, typing, reviewSize];
}

class PrefsCubit extends Cubit<StudyPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static StudyPrefs _read(AppServices services) {
    final store = services.preferences;
    final prefix = services.namespace;
    const fallback = StudyPrefs();
    return StudyPrefs(
      dailyGoal: store.getInt('$prefix.dailyGoal') ?? fallback.dailyGoal,
      strictAccents: store.getBool('$prefix.strictAccents') ?? false,
      typing: store.getBool('$prefix.typing') ?? true,
      reviewSize: store.getInt('$prefix.reviewSize') ?? fallback.reviewSize,
    );
  }

  void change({
    int? dailyGoal,
    bool? strictAccents,
    bool? typing,
    int? reviewSize,
  }) {
    final next = StudyPrefs(
      dailyGoal: dailyGoal ?? state.dailyGoal,
      strictAccents: strictAccents ?? state.strictAccents,
      typing: typing ?? state.typing,
      reviewSize: reviewSize ?? state.reviewSize,
    );
    final prefix = _services.namespace;
    _services.preferences
      ..setInt('$prefix.dailyGoal', next.dailyGoal)
      ..setBool('$prefix.strictAccents', next.strictAccents)
      ..setBool('$prefix.typing', next.typing)
      ..setInt('$prefix.reviewSize', next.reviewSize);
    emit(next);
  }
}
