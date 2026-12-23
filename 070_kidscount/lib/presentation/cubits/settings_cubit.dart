import 'package:kidscount/core/core.dart';

import '../../domain/family_settings.dart';

class FamilySettingsCubit extends Cubit<FamilySettings> {
  FamilySettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static FamilySettings _restore(AppServices s) {
    const d = FamilySettings();
    final p = s.preferences;
    final n = s.namespace;
    return FamilySettings(
      dailyMinutes: p.getInt('$n.dailyMinutes') ?? d.dailyMinutes,
      rounds: p.getInt('$n.rounds') ?? d.rounds,
      showAnswerAfter: p.getInt('$n.showAnswerAfter') ?? d.showAnswerAfter,
      isVibrating: p.getBool('$n.vibrating') ?? d.isVibrating,
      isCalm: p.getBool('$n.calm') ?? d.isCalm,
      playerId: p.getString('$n.playerId'),
      extraMinutes: p.getInt('$n.extraMinutes') ?? d.extraMinutes,
      extraDay: p.getString('$n.extraDay') ?? d.extraDay,
    );
  }

  Future<void> save(FamilySettings next) async {
    emit(next);
    final p = _services.preferences;
    final n = _services.namespace;
    await p.setInt('$n.dailyMinutes', next.dailyMinutes);
    await p.setInt('$n.rounds', next.rounds);
    await p.setInt('$n.showAnswerAfter', next.showAnswerAfter);
    await p.setBool('$n.vibrating', next.isVibrating);
    await p.setBool('$n.calm', next.isCalm);
    await p.setInt('$n.extraMinutes', next.extraMinutes);
    await p.setString('$n.extraDay', next.extraDay);
    if (next.playerId case final id?) await p.setString('$n.playerId', id);
  }

  void choosePlayer(String id) => save(state.copyWith(playerId: id));
}
