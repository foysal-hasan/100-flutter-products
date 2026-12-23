import 'package:flutter/services.dart';
import 'package:kidscount/core/core.dart';

import '../domain/family.dart';
import '../domain/level.dart';
import '../domain/player.dart';
import '../domain/session.dart';
import '../domain/skill.dart';
import '../domain/sticker.dart';
import 'cubits/settings_cubit.dart';

/// Strong colours that carry white text.
abstract final class Play {
  static const pink = Color(0xFFDB2777);
  static const blue = Color(0xFF0284C7);
  static const green = Color(0xFF059669);
  static const orange = Color(0xFFEA580C);
  static const purple = Color(0xFF7C3AED);
  static const star = Color(0xFFFBBF24);
}

extension FamilyContext on BuildContext {
  /// Rebuilds the caller when players, games, stickers or settings change.
  Family watchFamily() => Family(
    now: DateTime.now(),
    settings: watch<FamilySettingsCubit>().state,
    players: watch<CollectionCubit<Player>>().items,
    levels: watch<CollectionCubit<Level>>().items,
    sessions: watch<CollectionCubit<Session>>().items,
    stickers: watch<CollectionCubit<OwnedSticker>>().items,
  );

  Family readFamily() => Family(
    now: DateTime.now(),
    settings: read<FamilySettingsCubit>().state,
    players: read<CollectionCubit<Player>>().items,
    levels: read<CollectionCubit<Level>>().items,
    sessions: read<CollectionCubit<Session>>().items,
    stickers: read<CollectionCubit<OwnedSticker>>().items,
  );

  /// Short vibration, unless parents turned it off.
  void buzz({bool strong = false}) {
    if (!read<FamilySettingsCubit>().state.isVibrating) return;
    strong ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
  }
}

Color skillColor(Skill skill) => switch (skill) {
  Skill.counting || Skill.takingAway => Play.pink,
  Skill.shapes || Skill.sequence => Play.blue,
  Skill.tracing || Skill.adding => Play.green,
  Skill.compare || Skill.makeTen => Play.orange,
  Skill.pairs || Skill.patterns => Play.purple,
};

IconData skillIcon(Skill skill) => switch (skill) {
  Skill.counting => Icons.looks_3_rounded,
  Skill.shapes => Icons.category_rounded,
  Skill.tracing => Icons.draw_rounded,
  Skill.compare => Icons.balance_rounded,
  Skill.pairs => Icons.grid_view_rounded,
  Skill.sequence => Icons.linear_scale_rounded,
  Skill.patterns => Icons.auto_awesome_mosaic_rounded,
  Skill.adding => Icons.add_circle_rounded,
  Skill.takingAway => Icons.remove_circle_rounded,
  Skill.makeTen => Icons.apps_rounded,
};
