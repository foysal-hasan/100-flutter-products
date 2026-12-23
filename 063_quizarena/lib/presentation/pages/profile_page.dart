import 'package:quizarena/core/core.dart';

import '../../domain/career.dart';
import '../../domain/game_record.dart';
import '../../domain/question.dart';
import '../../domain/scoring.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/game_tile.dart';
import '../widgets/medal_icon.dart';
import 'category_page.dart';
import 'game_settings_page.dart';
import 'history_page.dart';
import 'medals_page.dart';
import 'saved_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final career = context.watchCareer;
    final name = context.watch<AccountCubit>().state.user?.name ?? 'You';
    final games = context.watchAll<GameRecord>();
    final saved = context.watchPlayer.savedIds.length;
    final mistakes = career.openMistakes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const GameSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            spacing: 16,
            children: [
              ProgressRing(
                value: levelProgress(career.xp),
                size: 88,
                thickness: 7,
                color: context.colors.tertiary,
                child: Avatar(name, size: 66),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge,
                    ),
                    Text(
                      'Level ${career.level}, ${Fmt.number(career.xp)} XP',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'Games', value: '${games.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Right',
                  value: Fmt.percent(career.accuracy),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Points',
                  value: Fmt.compact(career.totalPoints),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _Shortcut(
                  icon: Icons.replay_rounded,
                  label: '${mistakes.length} to correct',
                  onTap: () => context.playQuestions('Mistakes', [
                    for (final id in mistakes) ?context.findQuestion(id),
                  ]),
                ),
              ),
              Expanded(
                child: _Shortcut(
                  icon: Icons.bookmark_rounded,
                  label: '$saved saved',
                  onTap: () => context.push<void>(const SavedPage()),
                ),
              ),
            ],
          ),
          SectionHeader(
            'Medals',
            actionLabel: 'See all',
            onAction: () => context.push<void>(const MedalsPage()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final medal in context.watchMedals)
                Flexible(child: MedalIcon(progress: medal, size: 50)),
            ],
          ),
          const SectionHeader('Strengths'),
          _Strengths(career: career),
          SectionHeader(
            'Recent games',
            actionLabel: 'All games',
            onAction: () => context.push<void>(const HistoryPage()),
          ),
          if (games.isEmpty)
            const Text('Play a round and it shows up here.')
          else
            Card(
              child: Column(
                children: [
                  for (final game in games.take(4)) GameTile(game: game),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      spacing: 10,
      children: [
        Icon(icon, color: context.colors.primary, size: 22),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}

/// Accuracy per category, best first.
class _Strengths extends StatelessWidget {
  const _Strengths({required this.career});

  final Career career;

  @override
  Widget build(BuildContext context) {
    final stats = [for (final c in QuizCategory.values) career.statsOf(c)]
      ..sort((a, b) => b.accuracy.compareTo(a.accuracy));
    return Card(
      child: Column(
        children: [
          for (final entry in stats)
            InkWell(
              onTap: () =>
                  context.push<void>(CategoryPage(category: entry.category)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    CategoryBadge(entry.category, size: 32),
                    SizedBox(
                      width: 86,
                      child: Text(
                        entry.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: entry.accuracy,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        color: readable(context, entry.category.color),
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ),
                    SizedBox(
                      width: 42,
                      child: Text(
                        Fmt.percent(entry.accuracy),
                        textAlign: TextAlign.end,
                        style: context.text.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
