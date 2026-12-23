import 'package:codekata/core/core.dart';

import '../../domain/dojo_settings.dart';

class DojoSettingsCubit extends Cubit<DojoSettings> {
  DojoSettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static DojoSettings _restore(AppServices s) {
    const d = DojoSettings();
    final p = s.preferences;
    final n = s.namespace;
    return DojoSettings(
      dailyGoal: p.getInt('$n.dailyGoal') ?? d.dailyGoal,
      fontSize: p.getInt('$n.fontSize') ?? d.fontSize,
      autoIndent: p.getBool('$n.autoIndent') ?? d.autoIndent,
      sprintSeconds: p.getInt('$n.sprintSeconds') ?? d.sprintSeconds,
      tracks: {...?p.getStringList('$n.tracks')},
    );
  }

  Future<void> save(DojoSettings next) async {
    emit(next);
    final p = _services.preferences;
    final n = _services.namespace;
    await p.setInt('$n.dailyGoal', next.dailyGoal);
    await p.setInt('$n.fontSize', next.fontSize);
    await p.setBool('$n.autoIndent', next.autoIndent);
    await p.setInt('$n.sprintSeconds', next.sprintSeconds);
    await p.setStringList('$n.tracks', next.tracks.toList());
  }
}
