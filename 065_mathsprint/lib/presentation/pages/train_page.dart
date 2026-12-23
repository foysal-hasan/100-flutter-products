import 'package:mathsprint/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/player.dart';
import '../../domain/preset.dart';
import '../../domain/skill.dart';
import '../train_context.dart';
import '../widgets/player_button.dart';
import '../widgets/style.dart';
import '../widgets/today_cards.dart';
import 'duel_setup_page.dart';
import 'preset_page.dart';
import 'skill_page.dart';
import 'worksheet_page.dart';

class TrainPage extends StatelessWidget {
  const TrainPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('MathSprint'),
      actions: const [ThemeToggleButton(), PlayerButton()],
    ),
    body: CollectionView<Player>(
      builder: (context, _) {
        final player = context.watchPlayer!;
        final runs = context.watchRuns;
        final now = DateTime.now();
        final presets = context.watchAll<Preset>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            DailyCard(player: player, runs: runs),
            const SizedBox(height: 12),
            CoachCard(tip: coachTip(player, runs, now)),
            const SectionHeader('Skills'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.62,
              children: [
                for (final skill in Skill.values)
                  _SkillCard(skill: skill, level: player.levelOf(skill)),
              ],
            ),
            SectionHeader(
              'Your mixes',
              actionLabel: 'New mix',
              onAction: () => context.push<void>(const PresetPage()),
            ),
            if (presets.isEmpty)
              Text(
                'Combine skills, level and length into a run of your own.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final preset in presets) _PresetRow(preset: preset),
                  ],
                ),
              ),
            const SectionHeader('Away from the clock'),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: _ToolCard(
                    icon: Icons.people_alt_rounded,
                    title: 'Duel',
                    detail: 'Two players, one phone',
                    onTap: () => context.push<void>(const DuelSetupPage()),
                  ),
                ),
                Expanded(
                  child: _ToolCard(
                    icon: Icons.print_rounded,
                    title: 'Worksheet',
                    detail: 'Problems on paper',
                    onTap: () => context.push<void>(const WorksheetPage()),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.skill, required this.level});

  final Skill skill;
  final int level;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: () => context.push<void>(SkillPage(skill: skill)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SkillBadge(skill, size: 42),
            const Spacer(),
            Text(
              'L$level',
              semanticsLabel: 'Level $level',
              style: context.text.titleMedium,
            ),
          ],
        ),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(skill.label, style: context.text.titleSmall),
        ),
        const SizedBox(height: 6),
        LevelBar(level: level, color: skillColor(skill)),
      ],
    ),
  );
}

/// Eight segments, filled up to the level.
class LevelBar extends StatelessWidget {
  const LevelBar({super.key, required this.level, required this.color});

  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 3,
    children: [
      for (var i = 1; i <= maxLevel; i++)
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: i <= level ? color : context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
    ],
  );
}

class _PresetRow extends StatelessWidget {
  const _PresetRow({required this.preset});

  final Preset preset;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => context.startPreset(preset),
    leading: SizedBox(
      width: 46,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          for (final (i, skill) in preset.skills.take(2).indexed)
            Positioned(left: i * 16, child: SkillBadge(skill, size: 30)),
          const SizedBox(height: 34),
        ],
      ),
    ),
    title: Text(preset.name),
    subtitle: Text(preset.summary),
    trailing: IconButton(
      tooltip: 'Edit ${preset.name}',
      onPressed: () => context.push<void>(PresetPage(preset: preset)),
      icon: const Icon(Icons.edit_outlined, size: 20),
    ),
  );
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28, color: context.colors.primary),
        const SizedBox(height: 10),
        Text(title, style: context.text.titleMedium),
        Text(
          detail,
          maxLines: 2,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
