import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../pages/result_page.dart';
import 'category_style.dart';

IconData modeIcon(GameMode mode) => switch (mode) {
  GameMode.quick => Icons.bolt_rounded,
  GameMode.daily => Icons.today_rounded,
  GameMode.survival => Icons.favorite_rounded,
  GameMode.duel => Icons.sports_mma_rounded,
  GameMode.custom => Icons.edit_note_rounded,
  GameMode.practice => Icons.replay_rounded,
};

class GameTile extends StatelessWidget {
  const GameTile({super.key, required this.game});

  final GameRecord game;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () =>
        context.push<void>(ResultPage(recordId: game.id, isPast: true)),
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: categoryColor(game.category),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(modeIcon(game.mode), color: Colors.white, size: 22),
    ),
    title: Text(game.label, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      '${game.correct}/${game.total} right, ${Fmt.ago(game.playedAt)}',
    ),
    trailing: Text(Fmt.number(game.points), style: context.text.titleMedium),
  );
}
