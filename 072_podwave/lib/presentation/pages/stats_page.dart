import 'package:podwave/core/core.dart';

import '../../domain/listening.dart';
import '../../domain/podcast.dart';
import '../listener_context.dart';
import '../widgets/cover_art.dart';
import 'show_page.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = ListeningStats(context.all<ListenSession>());
    if (stats.sessions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Listening stats')),
        body: const EmptyState(
          icon: Icons.bar_chart_rounded,
          title: 'No listening yet',
          message: 'Play an episode and come back.',
        ),
      );
    }
    final goal = context.prefs.weeklyGoal;
    final week = stats.listenedWithin(7);
    final days = stats.lastDays(7);
    final byShow = stats.byShow(context.all<Episode>());
    final shows = {for (final s in context.all<Show>()) s.id: s};
    return Scaffold(
      appBar: AppBar(title: const Text('Listening stats')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(longDuration(week), style: context.text.displaySmall),
                Text(
                  week.inMinutes >= goal
                      ? 'this week. Goal reached!'
                      : 'this week, ${goal - week.inMinutes} min to your goal',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                BarChart(
                  height: 150,
                  format: (v) => v == 0 ? '' : '${v.round()}m',
                  points: [
                    for (final day in days)
                      ChartPoint(
                        Fmt.pattern('E', day),
                        stats.listenedOn(day).inMinutes.toDouble(),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.local_fire_department_rounded,
                  color: context.colors.tertiary,
                  value: '${stats.streak} days',
                  label: 'Streak',
                ),
              ),
              Expanded(
                child: StatTile(
                  icon: Icons.bolt_rounded,
                  value: longDuration(stats.saved),
                  label: 'Time saved',
                ),
              ),
              Expanded(
                child: StatTile(
                  icon: Icons.headphones_rounded,
                  value: longDuration(stats.total),
                  label: 'All time',
                ),
              ),
            ],
          ),
          const SectionHeader('Top shows'),
          for (final (id, time) in byShow)
            if (shows[id] case final show?)
              InkWell(
                onTap: () => context.push<void>(ShowPage(showId: id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.sm),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 48,
                        child: ShowArt(show, radius: 12),
                      ),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    show.title,
                                    style: context.text.titleSmall,
                                  ),
                                ),
                                Text(longDuration(time)),
                              ],
                            ),
                            const SizedBox(height: Gap.sm),
                            LinearProgressIndicator(
                              value: time.inSeconds / byShow.first.$2.inSeconds,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(6),
                              backgroundColor: context.colors.outlineVariant,
                            ),
                          ],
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
