import 'package:quizarena/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../pages/duel_page.dart';
import 'category_style.dart';

Color duelColor(DuelStatus status) => switch (status) {
  DuelStatus.yourTurn => const Color(0xFFEAB308),
  DuelStatus.waiting => const Color(0xFF60A5FA),
  DuelStatus.won => goodColor,
  DuelStatus.draw => const Color(0xFF94A3B8),
  DuelStatus.lost || DuelStatus.expired => badColor,
};

String timeLeft(Duration left) => left.inHours > 0
    ? '${left.inHours} h left'
    : '${left.inMinutes.clamp(1, 59)} min left';

class DuelTile extends StatelessWidget {
  const DuelTile({super.key, required this.duel, required this.rival});

  final Duel duel;
  final Rival rival;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = duel.statusAt(now);
    final color = duelColor(status);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(DuelPage(duelId: duel.id)),
      child: Row(
        spacing: 12,
        children: [
          Avatar(rival.name, size: 46),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  rival.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${duel.category?.label ?? 'Mixed'}, ${switch (status) {
                    DuelStatus.yourTurn => timeLeft(duel.expiresAt.difference(now)),
                    DuelStatus.waiting => 'waiting for an answer',
                    _ => Fmt.ago(duel.createdAt),
                  }}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: [
              Pill(status.label, color: readable(context, color)),
              if (status.isFinished && status != DuelStatus.expired)
                Text(
                  '${duel.myTotal} : ${duel.theirTotal}',
                  style: context.text.titleSmall,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
