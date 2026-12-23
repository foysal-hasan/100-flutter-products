import 'package:kidscount/core/core.dart';

import '../../domain/session.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import '../widgets/game_tile.dart';

/// One skill of one child, for parents.
class SkillPage extends StatelessWidget {
  const SkillPage({super.key, required this.playerId, required this.skill});

  final String playerId;
  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final name =
        family.players.where((p) => p.id == playerId).firstOrNull?.name ?? '';
    final games = family
        .gamesOf(playerId)
        .where((s) => s.skill == skill)
        .toList();
    final tricky = <String, int>{};
    for (final m in games.take(10).expand((g) => g.mistakes)) {
      tricky[m] = (tricky[m] ?? 0) + 1;
    }
    final ordered = tricky.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final trend = [for (final g in games.reversed) g.correct / g.total * 100];
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: skillColor(skill),
                child: Icon(skillIcon(skill), color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(skill.goal, style: context.text.headlineSmall),
                    Text(
                      games.isEmpty
                          ? masteryOf(games).label
                          : '${masteryOf(games).label}, ${Fmt.percent(accuracy(games.take(5)))} right at the first try lately',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (trend.length > 2) ...[
            const SizedBox(height: 20),
            AppCard(
              child: LineChart(
                values: trend,
                height: 100,
                color: skillColor(skill),
                labels: [
                  Fmt.dayMonth(games.last.playedAt),
                  Fmt.dayMonth(games.first.playedAt),
                ],
              ),
            ),
          ],
          const SectionHeader('Away from the screen'),
          Text(skill.tip, style: context.text.bodyLarge),
          if (ordered.isNotEmpty) ...[
            const SectionHeader('Needed a second try'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in ordered.take(8))
                  Chip(
                    label: Text(e.value == 1 ? e.key : '${e.key} (${e.value})'),
                  ),
              ],
            ),
          ],
          const SectionHeader('Games'),
          if (games.isEmpty)
            Text(
              '$name has not played this yet.',
              style: context.text.bodyMedium,
            )
          else
            Card(
              child: Column(
                children: [for (final g in games) GameTile(session: g)],
              ),
            ),
        ],
      ),
    );
  }
}
