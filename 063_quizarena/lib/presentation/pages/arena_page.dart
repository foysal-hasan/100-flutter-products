import 'package:quizarena/core/core.dart';

import '../../domain/career.dart';
import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../../domain/question.dart';
import '../../domain/scoring.dart';
import '../arena_context.dart';
import '../widgets/arena_header.dart';
import '../widgets/category_style.dart';
import '../widgets/duel_tile.dart';
import '../widgets/top_actions.dart';
import 'category_page.dart';

class ArenaPage extends StatelessWidget {
  const ArenaPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('QuizArena'),
      actions: const [ThemeToggleButton(), TopActions()],
    ),
    body: CollectionView<Question>(
      builder: (context, _) {
        final career = context.watchCareer;
        final now = DateTime.now();
        final open = context
            .watchAll<Duel>()
            .where((d) => d.statusAt(now) == DuelStatus.yourTurn)
            .toList();
        final rivals = {for (final r in context.watchAll<Rival>()) r.id: r};
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            LevelBar(career: career),
            const SizedBox(height: 14),
            DailyCard(career: career),
            const SizedBox(height: 12),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: _ModeCard(
                    icon: Icons.bolt_rounded,
                    title: 'Quick game',
                    detail: 'Mixed questions',
                    color: const Color(0xFFEAB308),
                    onTap: context.playQuick,
                  ),
                ),
                Expanded(
                  child: _ModeCard(
                    icon: Icons.favorite_rounded,
                    title: 'Survival',
                    detail: career.survivalBest == 0
                        ? 'Three lives'
                        : 'Your best: ${career.survivalBest}',
                    color: badColor,
                    onTap: context.playSurvival,
                  ),
                ),
              ],
            ),
            if (open.isNotEmpty) ...[
              SectionHeader(
                'Your turn',
                actionLabel: 'All duels',
                onAction: () => AppShell.goTo(context, 1),
              ),
              for (final duel in open.take(2))
                if (rivals[duel.opponentId] case final rival?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DuelTile(duel: duel, rival: rival),
                  ),
            ],
            const SectionHeader('Categories'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.22,
              children: [
                for (final category in QuizCategory.values)
                  _CategoryCard(stats: career.statsOf(category)),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 12),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium,
        ),
        Text(
          detail,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.stats});

  final CategoryStats stats;

  @override
  Widget build(BuildContext context) {
    final category = stats.category;
    return InkWell(
      onTap: () => context.push<void>(CategoryPage(category: category)),
      borderRadius: BorderRadius.circular(18),
      child: ArtTile(
        color: category.color,
        seed: category.index,
        radius: 18,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(category.icon, color: Colors.white, size: 32),
                  const Spacer(),
                  Text(
                    'Lv ${stats.level}',
                    style: context.text.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: levelProgress(stats.xp),
                minHeight: 5,
                borderRadius: BorderRadius.circular(5),
                color: Colors.white,
                backgroundColor: Colors.white30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
