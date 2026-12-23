import 'package:trailmark/core/core.dart';

import '../../domain/hike.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/hike_row.dart';
import 'awards_page.dart';
import 'hike_page.dart';
import 'history_page.dart';

class LogPage extends StatelessWidget {
  const LogPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Your hikes'),
      actions: [
        TextButton.icon(
          onPressed: () => context.push<void>(const AwardsPage()),
          icon: const Icon(Icons.emoji_events_outlined, size: 20),
          label: const Text('Awards'),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: CollectionView<Hike>(
      empty: const EmptyState(
        icon: Icons.hiking_rounded,
        title: 'No hikes logged',
        message: 'Start a trail or log one you already walked.',
      ),
      builder: (context, unsorted) {
        final hikes = [...unsorted]..sort((a, b) => b.date.compareTo(a.date));
        final stats = HikeStats(hikes, DateTime.now());
        final settings = context.watch<SettingsCubit>().state;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _WeekCard(stats: stats),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.sm,
              children: [
                for (final (label, value) in [
                  ('Walked', settings.distance(stats.km)),
                  ('Climbed', settings.height(stats.gain)),
                  ('On trail', '${stats.minutes ~/ 60}h'),
                ])
                  Expanded(
                    child: StatTile(label: label, value: value),
                  ),
              ],
            ),
            const SectionHeader('Six months'),
            AppCard(
              child: BarChart(
                height: 150,
                highlight: 5,
                format: (v) => v == 0 ? '' : v.toStringAsFixed(0),
                points: [
                  for (final (month, km) in stats.monthly(6))
                    ChartPoint(
                      Fmt.pattern('MMM', month),
                      settings.imperial ? km * 0.621371 : km,
                    ),
                ],
              ),
            ),
            const SectionHeader('Personal bests'),
            for (final (icon, label, hike, value) in [
              (
                Icons.straighten_rounded,
                'Longest',
                stats.longest,
                settings.distance(stats.longest?.km ?? 0),
              ),
              (
                Icons.terrain_rounded,
                'Highest point',
                stats.highest,
                settings.height(stats.highest?.summit ?? 0),
              ),
              (
                Icons.trending_up_rounded,
                'Biggest climb',
                stats.biggestClimb,
                settings.height(stats.biggestClimb?.gain ?? 0),
              ),
            ])
              if (hike != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon, color: context.colors.tertiary),
                  title: Text(label),
                  subtitle: Text(hike.trailName),
                  trailing: Text(value, style: context.text.titleMedium),
                  onTap: () => context.push<void>(HikePage(hikeId: hike.id)),
                ),
            SectionHeader(
              'Recent',
              actionLabel: 'All ${hikes.length}',
              onAction: () => context.push<void>(const HistoryPage()),
            ),
            for (final h in hikes.take(4)) HikeRow(hike: h),
          ],
        );
      },
    ),
  );
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.stats});

  final HikeStats stats;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final goal = settings.weeklyGoal.toDouble();
    final left = goal - stats.kmThisWeek;
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            value: stats.kmThisWeek / goal,
            size: 104,
            thickness: 11,
            color: context.colors.tertiary,
            child: Text(
              Fmt.percent((stats.kmThisWeek / goal).clamp(0, 9.99)),
              style: context.text.titleLarge,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings.distance(stats.kmThisWeek),
                  style: context.text.headlineMedium,
                ),
                Text(
                  left <= 0
                      ? 'Weekly goal reached'
                      : '${settings.distance(left)} to your weekly goal',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Pill(
                  '${stats.weekStreak} week streak',
                  icon: Icons.bolt_rounded,
                  color: context.colors.tertiary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
