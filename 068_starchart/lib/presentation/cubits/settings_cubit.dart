import 'package:starchart/core/core.dart';

import '../../domain/sky_settings.dart';

class SkySettingsCubit extends Cubit<SkySettings> {
  SkySettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static SkySettings _restore(AppServices s) {
    const d = SkySettings();
    final p = s.preferences;
    final n = s.namespace;
    final birthday = p.getString('$n.birthday');
    return SkySettings(
      siteId: p.getString('$n.siteId') ?? d.siteId,
      isImperial: p.getBool('$n.imperial') ?? d.isImperial,
      isRedLight: p.getBool('$n.redLight') ?? d.isRedLight,
      showLines: p.getBool('$n.showLines') ?? d.showLines,
      showNames: p.getBool('$n.showNames') ?? d.showNames,
      birthday: birthday == null ? null : DateTime.tryParse(birthday),
    );
  }

  Future<void> save(SkySettings next) async {
    emit(next);
    final p = _services.preferences;
    final n = _services.namespace;
    await p.setString('$n.siteId', next.siteId);
    await p.setBool('$n.imperial', next.isImperial);
    await p.setBool('$n.redLight', next.isRedLight);
    await p.setBool('$n.showLines', next.showLines);
    await p.setBool('$n.showNames', next.showNames);
    if (next.birthday case final birthday?) {
      await p.setString('$n.birthday', birthday.toIso8601String());
    }
  }
}
