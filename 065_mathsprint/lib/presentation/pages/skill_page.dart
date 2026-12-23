import 'dart:math';

import 'package:mathsprint/core/core.dart';

import '../../domain/player.dart';
import '../../domain/run.dart';
import '../../domain/skill.dart';
import '../../domain/trick.dart';
import '../cubits/prefs_cubit.dart';
import '../train_context.dart';
import '../widgets/run_tile.dart';
import '../widgets/style.dart';
import 'trick_page.dart';

/// Level, records and run types of one skill.
class SkillPage extends StatefulWidget {
  const SkillPage({super.key, required this.skill});

  final Skill skill;

  @override
  State<SkillPage> createState() => _SkillPageState();
}

class _SkillPageState extends State<SkillPage> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final skill = widget.skill;
    final player = context.watchPlayer;
    if (player == null) return const Scaffold();
    final current = player.levelOf(skill);
    final level = _picked ?? current;
    final runs = context.watchRuns.where((r) => r.skill == skill).toList();
    final tricks = context
        .watchAll<Trick>()
        .where((t) => t.skill == skill)
        .toList();
    final trend = runs
        .where((r) => r.kind.isRanked)
        .take(10)
        .toList()
        .reversed
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(skill.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _LevelPicker(
            skill: skill,
            current: current,
            selected: level,
            onSelected: (l) => setState(() => _picked = l),
          ),
          const SizedBox(height: 14),
          for (final kind in const [
            RunKind.sprint,
            RunKind.marathon,
            RunKind.survival,
            RunKind.practice,
          ])
            _KindRow(skill: skill, kind: kind, level: level, runs: runs),
          if (trend.length > 2) ...[
            const SectionHeader('Seconds per answer'),
            AppCard(
              child: LineChart(
                height: 96,
                color: skillColor(skill),
                values: [for (final r in trend) r.secondsPerAnswer],
                labels: [
                  '${Fmt.dayMonth(trend.first.at)}, '
                      '${secondsLabel(trend.first.secondsPerAnswer)}',
                  '${Fmt.dayMonth(trend.last.at)}, '
                      '${secondsLabel(trend.last.secondsPerAnswer)}',
                ],
              ),
            ),
          ],
          if (tricks.isNotEmpty) ...[
            const SectionHeader('Tricks that help'),
            Card(
              child: Column(
                children: [
                  for (final trick in tricks)
                    ListTile(
                      onTap: () => context.push<void>(TrickPage(trick: trick)),
                      leading: const Icon(Icons.lightbulb_outline_rounded),
                      title: Text(trick.title),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ),
          ],
          if (runs.isNotEmpty) ...[
            const SectionHeader('Your runs'),
            Card(
              child: Column(
                children: [for (final run in runs.take(6)) RunTile(run: run)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LevelPicker extends StatelessWidget {
  const _LevelPicker({
    required this.skill,
    required this.current,
    required this.selected,
    required this.onSelected,
  });

  final Skill skill;
  final int current;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final color = skillColor(skill);
    // A fixed seed keeps the samples stable while the page rebuilds.
    final factory = ProblemFactory(Random(selected));
    final samples = [
      for (var i = 0; i < 3; i++) factory.next(skill, selected).text,
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selected == current ? 'Your level' : 'Level $selected',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 5,
            children: [
              for (var level = 1; level <= maxLevel; level++)
                Expanded(
                  child: Material(
                    color: level == selected
                        ? color
                        : level <= current
                        ? color.withValues(alpha: 0.22)
                        : context.colors.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => onSelected(level),
                      child: SizedBox(
                        height: 42,
                        child: Center(
                          child: Text(
                            '$level',
                            semanticsLabel: 'Level $level',
                            style: context.text.titleMedium?.copyWith(
                              color: level == selected ? Colors.white : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            samples.join('     '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            selected == current && current < maxLevel
                ? 'To move up: $minAnswersForLevel answers, 90% right, under '
                      '${secondsLabel(targetSeconds(current))} each.'
                : '${pointsPerAnswer(selected)} points per right answer.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _KindRow extends StatelessWidget {
  const _KindRow({
    required this.skill,
    required this.kind,
    required this.level,
    required this.runs,
  });

  final Skill skill;
  final RunKind kind;
  final int level;
  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final seconds = context.watch<PrefsCubit>().state.sprintSeconds;
    final best = kind.isRanked
        ? bestRun(
            runs,
            kind: kind,
            skill: skill,
            level: level,
            limitSeconds: kind == RunKind.sprint ? seconds : 0,
          )
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.startSkill(skill, kind, level: level),
        child: Row(
          spacing: 14,
          children: [
            Icon(runIcon(kind), size: 30, color: context.colors.primary),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind == RunKind.sprint ? 'Sprint, $seconds s' : kind.label,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    kind.description,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (best != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(runFigure(best), style: context.text.titleMedium),
                  Text('best', style: context.text.labelSmall),
                ],
              )
            else
              const Icon(Icons.play_arrow_rounded),
          ],
        ),
      ),
    );
  }
}
