import 'package:daybook/core/core.dart';

enum ReadingSize {
  small('Small', 15),
  medium('Medium', 17),
  large('Large', 20);

  const ReadingSize(this.label, this.points);

  final String label;
  final double points;
}

class DiaryPrefs extends Equatable {
  const DiaryPrefs({
    this.dailyWords = 50,
    this.weekStart = DateTime.monday,
    this.showPreviews = true,
    this.readingSize = ReadingSize.medium,
  });

  /// Words a day that count as done.
  final int dailyWords;
  final int weekStart;

  /// Hides entry text in lists when false.
  final bool showPreviews;
  final ReadingSize readingSize;

  @override
  List<Object?> get props => [dailyWords, weekStart, showPreviews, readingSize];
}

/// Persisted [DiaryPrefs].
class PrefsCubit extends Cubit<DiaryPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static DiaryPrefs _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    const base = DiaryPrefs();
    return DiaryPrefs(
      dailyWords: p.getInt('$n.dailyWords') ?? base.dailyWords,
      weekStart: p.getInt('$n.weekStart') ?? base.weekStart,
      showPreviews: p.getBool('$n.showPreviews') ?? base.showPreviews,
      readingSize:
          ReadingSize.values.asNameMap()[p.getString('$n.readingSize')] ??
          base.readingSize,
    );
  }

  void setDailyWords(int value) {
    _services.preferences.setInt('${_services.namespace}.dailyWords', value);
    emit(_restore(_services));
  }

  void setWeekStart(int value) {
    _services.preferences.setInt('${_services.namespace}.weekStart', value);
    emit(_restore(_services));
  }

  void setShowPreviews(bool value) {
    _services.preferences.setBool('${_services.namespace}.showPreviews', value);
    emit(_restore(_services));
  }

  void setReadingSize(ReadingSize value) {
    _services.preferences.setString(
      '${_services.namespace}.readingSize',
      value.name,
    );
    emit(_restore(_services));
  }
}
