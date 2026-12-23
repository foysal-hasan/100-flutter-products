import 'package:mathsprint/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/daily.dart';
import '../../domain/run.dart';
import '../../domain/skill.dart';
import '../train_context.dart';
import '../widgets/award_icon.dart';
import '../widgets/player_button.dart';
import '../widgets/run_tile.dart';
import '../widgets/style.dart';
import 'awards_page.dart';
import 'history_page.dart';
import 'skill_page.dart';
import 'train_settings_page.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watchPlayer;
    final runs = context.watchRuns;
    final answers = runs.fold(0, (sum, r) => sum + r.answers.length);
    final correct = runs.fold(0, (sum, r) => sum + r.correct);
    return Scaffold(
      appBar: AppBar(
        title: Text(player == null ? 'Progress' : '${player.name}\'s progress'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const TrainSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const PlayerButton(),
        ],
      ),
      body: player == null || runs.isEmpty
          ? EmptyState(
              icon: Icons.query_stats_rounded,
              title: 'No runs yet',
              message: 'One minute is enough to see your first numbers.',
              actionLabel: 'Start training',
              onAction: () => AppShell.goTo(context, 0),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Runs',
                        value: '${runs.length}',
                        icon: Icons.flag_rounded,
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Solved',
                        value: Fmt.number(correct),
                        icon: Icons.check_circle_rounded,
                        color: goodGreen,
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Right',
                        value: Fmt.percent(
                          answers == 0 ? 0 : correct / answers,
                        ),
                        icon: Icons.gps_fixed_rounded,
                        color: context.colors.tertiary,
                      ),
                    ),
                  ],
                ),
                const SectionHeader('Problems solved'),
                _Fortnight(runs: runs),
                const SectionHeader('Speed by skill'),
                _SkillSpeeds(runs: runs),
                SectionHeader(
                  'Awards',
                  actionLabel: 'See all',
                  onAction: () => context.push<void>(const AwardsPage()),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final award in awardsFor(player, runs, DateTime.now()))
                      AwardIcon(progress: award, size: 48),
                  ],
                ),
                SectionHeader(
                  'Latest runs',
                  actionLabel: 'History',
                  onAction: () => context.push<void>(const HistoryPage()),
                ),
                Card(
                  child: Column(
                    children: [
                      for (final run in runs.take(4)) RunTile(run: run),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// Right answers per day over two weeks.
class _Fortnight extends StatelessWidget {
  const _Fortnight({required this.runs});

  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AppCard(
      child: BarChart(
        height: 130,
        points: [
          for (var i = 13; i >= 0; i--)
            ChartPoint(
              i % 3 == 1 || i == 0 ? '${daysBefore(now, i).day}' : '',
              runs
                  .where((r) => r.at.isSameDay(daysBefore(now, i)))
                  .fold(0, (sum, r) => sum + r.correct)
                  .toDouble(),
            ),
        ],
      ),
    );
  }
}

/// Average seconds per answer over the last three ranked runs of each skill.
class _SkillSpeeds extends StatelessWidget {
  const _SkillSpeeds({required this.runs});

  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final rows = <(Skill, double)>[
      for (final skill in Skill.values)
        if (runs
                .where((r) => r.skill == skill && r.kind.isRanked)
                .take(3)
                .toList()
            case final latest when latest.isNotEmpty)
          (
            skill,
            latest.fold(0.0, (sum, r) => sum + r.secondsPerAnswer) /
                latest.length,
          ),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    if (rows.isEmpty) {
      return Text(
        'Run a sprint in any skill to compare them.',
        style: context.text.bodyLarge,
      );
    }
    final slowest = rows.last.$2;
    return Card(
      child: Column(
        children: [
          for (final (skill, seconds) in rows)
            InkWell(
              onTap: () => context.push<void>(SkillPage(skill: skill)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    SkillBadge(skill, size: 32),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: seconds / slowest,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(4),
                        color: skillColor(skill),
                        backgroundColor: Colors.transparent,
                        semanticsLabel: skill.label,
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        secondsLabel(seconds),
                        textAlign: TextAlign.end,
                        style: context.text.titleSmall,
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
