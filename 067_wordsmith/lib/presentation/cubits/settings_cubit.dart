import 'package:wordsmith/core/core.dart';

import '../../domain/reader_settings.dart';

class ReaderSettingsCubit extends Cubit<ReaderSettings> {
  ReaderSettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static ReaderSettings _restore(AppServices s) {
    const d = ReaderSettings();
    final p = s.preferences;
    final n = s.namespace;
    return ReaderSettings(
      dailyGoal: p.getInt('$n.dailyGoal') ?? d.dailyGoal,
      newPerDay: p.getInt('$n.newPerDay') ?? d.newPerDay,
      showPhonetic: p.getBool('$n.showPhonetic') ?? d.showPhonetic,
      forgiveTypos: p.getBool('$n.forgiveTypos') ?? d.forgiveTypos,
    );
  }

  Future<void> save(ReaderSettings next) async {
    emit(next);
    final p = _services.preferences;
    final n = _services.namespace;
    await p.setInt('$n.dailyGoal', next.dailyGoal);
    await p.setInt('$n.newPerDay', next.newPerDay);
    await p.setBool('$n.showPhonetic', next.showPhonetic);
    await p.setBool('$n.forgiveTypos', next.forgiveTypos);
  }
}

/// Dictionary entries opened recently, newest first.
class RecentWordsCubit extends Cubit<List<String>> {
  RecentWordsCubit(this._services)
    : super(_services.preferences.getStringList(_key(_services)) ?? const []);

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.recentWords';

  void open(String wordId) =>
      _save([wordId, ...state.where((id) => id != wordId)].take(8).toList());

  void clear() => _save(const []);

  void _save(List<String> next) {
    emit(next);
    _services.preferences.setStringList(_key(_services), next);
  }
}
