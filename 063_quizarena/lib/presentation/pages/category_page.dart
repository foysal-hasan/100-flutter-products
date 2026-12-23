import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../../domain/player.dart';
import '../../domain/question.dart';
import '../../domain/scoring.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/game_tile.dart';
import 'rival_page.dart';

/// Mastery, difficulty choice and best players of one category.
class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key, required this.category});

  final QuizCategory category;

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  Difficulty? _difficulty;

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final career = context.watchCareer;
    final stats = career.statsOf(category);
    final questions = context
        .watchAll<Question>()
        .where((q) => q.category == category)
        .toList();
    final mistakes = [
      for (final q in questions)
        if (career.openMistakes.contains(q.id)) q,
    ];
    final games = context
        .watchAll<GameRecord>()
        .where((g) => g.category == category)
        .take(4)
        .toList();
    final experts = context
        .watchAll<Rival>()
        .where((r) => r.favourite == category)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(category.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ArtTile(
            color: category.color,
            seed: category.index,
            radius: 22,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(category.icon, color: Colors.white, size: 48),
                      const Spacer(),
                      Text(
                        'Level ${stats.level}',
                        style: context.text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  LinearProgressIndicator(
                    value: levelProgress(stats.xp),
                    minHeight: 9,
                    borderRadius: BorderRadius.circular(9),
                    color: Colors.white,
                    backgroundColor: Colors.white30,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${xpForLevel(stats.level + 1) - stats.xp} XP to the next '
                    'level',
                    style: context.text.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'Answered', value: '${stats.answered}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Right',
                  value: Fmt.percent(stats.accuracy),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Questions',
                  value: '${questions.length}',
                ),
              ),
            ],
          ),
          const SectionHeader('Difficulty'),
          ChoiceChips<Difficulty?>(
            values: const [null, ...Difficulty.values],
            selected: _difficulty,
            labelOf: (d) => d?.label ?? 'Any',
            onSelected: (d) => setState(() => _difficulty = d),
          ),
          const SizedBox(height: 8),
          Text(
            'Medium answers are worth 25% more, hard ones 50% more.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (mistakes.isNotEmpty) ...[
            const SizedBox(height: 14),
            AppCard(
              onTap: () => context.playQuestions('Mistakes', mistakes),
              child: Row(
                spacing: 12,
                children: [
                  Icon(Icons.replay_rounded, color: context.colors.primary),
                  Expanded(
                    child: Text(
                      mistakes.length == 1
                          ? '1 question to correct'
                          : '${mistakes.length} questions to correct',
                      style: context.text.titleSmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          if (games.isNotEmpty) ...[
            const SectionHeader('Your games here'),
            Card(
              child: Column(
                children: [for (final game in games) GameTile(game: game)],
              ),
            ),
          ],
          if (experts.isNotEmpty) ...[
            const SectionHeader('Players to beat'),
            Card(
              child: Column(
                children: [
                  for (final rival in experts)
                    ListTile(
                      onTap: () =>
                          context.push<void>(RivalPage(rivalId: rival.id)),
                      leading: Avatar(rival.name, size: 38),
                      title: Text(rival.name),
                      subtitle: Text(rival.motto),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FilledButton(
          onPressed: () =>
              context.playQuick(category: category, difficulty: _difficulty),
          child: Text('Play ${category.label}'),
        ),
      ),
    );
  }
}
