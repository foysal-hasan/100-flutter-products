import 'package:calmspace/core/core.dart';

import '../../domain/course.dart';
import '../../domain/practice.dart';
import '../../domain/wellbeing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/practice_garden.dart';
import '../widgets/sitting_tile.dart';
import 'journal_page.dart';
import 'milestones_page.dart';
import 'mood_page.dart';

class JourneyPage extends StatelessWidget {
  const JourneyPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Journey')),
    body: CollectionView<Sitting>(
      empty: const EmptyState(
        icon: Icons.timeline_rounded,
        title: 'Your journey starts here',
        message: 'Finished sessions appear on this page.',
      ),
      builder: (context, _) {
        final now = DateTime.now();
        final sittings = context.watchSittings();
        final prefs = context.prefs;
        final week = minutesByDay(sittings, now);
        final total = sittings.fold<int>(0, (s, d) => s + d.minutes);
        final streak = practiceStreak(sittings, now, grace: prefs.grace);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              '${week.fold<int>(0, (s, d) => s + d.$2)} mindful minutes',
              style: context.text.headlineMedium,
            ),
            Text(
              'Last 7 days, with a goal of ${prefs.goalMinutes} a day',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xl),
            BarChart(
              highlight: 6,
              color: context.colors.tertiary,
              format: (v) => v == 0 ? '' : '${v.round()}',
              points: [
                for (final (day, minutes) in week)
                  ChartPoint(Fmt.pattern('E', day), minutes.toDouble()),
              ],
            ),
            const SizedBox(height: Gap.lg),
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'In a row',
                    value: '$streak ${streak == 1 ? 'day' : 'days'}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'All time',
                    value: '${Fmt.number(total)} min',
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            const _Doors(),
            const SectionHeader('Ten weeks'),
            PracticeGarden(sittings: sittings),
            const SectionHeader('Practices'),
            for (final sitting in sittings) SittingTile(sitting),
          ],
        );
      },
    ),
  );
}

class _Doors extends StatelessWidget {
  const _Doors();

  @override
  Widget build(BuildContext context) {
    final sittings = context.watchSittings();
    final entries = context.watch<CollectionCubit<JournalEntry>>().items;
    final helps = whatHelps(sittings).firstOrNull;
    final reached = watchMilestones(context).where((m) => m.reached).length;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _Door(
            icon: Icons.insights_rounded,
            title: 'Mood',
            detail: helps == null
                ? 'See what lifts you'
                : '${helps.title} helps most',
            page: const MoodPage(),
          ),
          const Divider(indent: 56),
          _Door(
            icon: Icons.menu_book_rounded,
            title: 'Journal',
            detail: '${entries.length} entries',
            page: const JournalPage(),
          ),
          const Divider(indent: 56),
          _Door(
            icon: Icons.landscape_outlined,
            title: 'Milestones',
            detail: '$reached reached',
            page: const MilestonesPage(),
          ),
        ],
      ),
    );
  }
}

class _Door extends StatelessWidget {
  const _Door({
    required this.icon,
    required this.title,
    required this.detail,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.colors.primary),
    title: Text(title),
    subtitle: Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(page),
  );
}

/// Milestones from everything the user has done so far.
List<Milestone> watchMilestones(BuildContext context) {
  final now = DateTime.now();
  final sittings = context.watchSittings();
  return milestones(
    sittings,
    now,
    grace: context.prefs.grace,
    journalEntries: context.watch<CollectionCubit<JournalEntry>>().items.length,
    coursesFinished: context
        .watch<CollectionCubit<Course>>()
        .items
        .where((c) => CourseProgress(c, sittings, now).finished)
        .length,
  );
}
