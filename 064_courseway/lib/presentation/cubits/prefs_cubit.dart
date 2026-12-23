import 'package:courseway/core/core.dart';

import '../../domain/study_plan.dart';

/// Reading and planning preferences, stored on the device.
class LearnPrefs extends Equatable {
  const LearnPrefs({this.rhythm = const StudyRhythm(), this.textScale = 1});

  static const textScales = [0.9, 1.0, 1.15, 1.3];

  final StudyRhythm rhythm;

  /// Size of lesson texts.
  final double textScale;

  @override
  List<Object?> get props => [rhythm, textScale];
}

class PrefsCubit extends Cubit<LearnPrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static LearnPrefs _read(AppServices services) {
    final store = services.preferences;
    final prefix = services.namespace;
    const fallback = StudyRhythm();
    return LearnPrefs(
      rhythm: StudyRhythm(
        weekdays:
            store.getStringList('$prefix.weekdays')?.map(int.parse).toSet() ??
            fallback.weekdays,
        minutes: store.getInt('$prefix.minutes') ?? fallback.minutes,
      ),
      textScale: store.getDouble('$prefix.textScale') ?? 1,
    );
  }

  void setTextScale(double scale) {
    _services.preferences.setDouble('${_services.namespace}.textScale', scale);
    emit(LearnPrefs(rhythm: state.rhythm, textScale: scale));
  }

  void setMinutes(int minutes) {
    _services.preferences.setInt('${_services.namespace}.minutes', minutes);
    _setRhythm(state.rhythm.weekdays, minutes);
  }

  void toggleWeekday(int weekday) {
    final days = state.rhythm.weekdays;
    final next = days.contains(weekday)
        ? days.difference({weekday})
        : {...days, weekday};
    _services.preferences.setStringList('${_services.namespace}.weekdays', [
      for (final day in next) '$day',
    ]);
    _setRhythm(next, state.rhythm.minutes);
  }

  void _setRhythm(Set<int> weekdays, int minutes) => emit(
    LearnPrefs(
      rhythm: StudyRhythm(weekdays: weekdays, minutes: minutes),
      textScale: state.textScale,
    ),
  );
}
