import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/focus_heatmap.dart';
import '../widgets/insight_cards.dart';
import '../widgets/visuals.dart';
import 'history_page.dart';
import 'milestones_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Insights'),
      actions: [
        IconButton(
          tooltip: 'Milestones',
          onPressed: () => context.push<void>(const MilestonesPage()),
          icon: const Icon(Icons.emoji_events_outlined),
        ),
        IconButton(
          tooltip: 'History',
          onPressed: () => context.push<void>(const HistoryPage()),
          icon: const Icon(Icons.history_rounded),
        ),
      ],
    ),
    body: CollectionView<FocusSession>(
      empty: const EmptyState(
        icon: Icons.hourglass_empty_rounded,
        title: 'No sessions yet',
        message: 'Finish a focus round to see patterns here.',
      ),
      builder: (context, all) {
        final now = DateTime.now();
        final goal = context.select((PrefsCubit c) => c.state.dailyGoal);
        final sessions = sessionsWithin(all, now, _days);
        final heatmap = focusHeatmap(sessionsWithin(all, now, 56));
        final best = bestHour(heatmap);
        final rating = averageRating(sessions);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            ChoiceChips<int>(
              values: const [7, 30],
              selected: _days,
              labelOf: (d) => 'Last $d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: Gap.lg),
            TrendCard(all: all, days: _days, goal: goal, now: now),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Goal streak',
                    value: '${goalStreak(all, now, goal)} d',
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Sessions',
                    value: '${sessions.length}',
                    icon: Icons.timer_outlined,
                    color: restColor,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Avg. focus',
                    value: rating == 0 ? 'None' : rating.toStringAsFixed(1),
                    icon: Icons.center_focus_strong_rounded,
                    color: const Color(0xFFEAB308),
                  ),
                ),
              ],
            ),
            const SectionHeader('Where it went'),
            ProjectSplit(sessions: sessions),
            const SectionHeader('Your best hours'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    best == null
                        ? 'Not enough sessions yet.'
                        : 'You focus most between $best:00 and ${best + 2}:00.',
                    style: context.text.bodyLarge,
                  ),
                  const SizedBox(height: Gap.md),
                  FocusHeatmap(minutes: heatmap),
                ],
              ),
            ),
            const SectionHeader('What pulls you away'),
            DistractionCard(sessions: sessions),
          ],
        );
      },
    ),
  );
}
