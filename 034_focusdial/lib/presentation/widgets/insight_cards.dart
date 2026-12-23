import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../pages/project_page.dart';
import 'visuals.dart';

/// Focus per day against the goal, with the change to the period before.
class TrendCard extends StatelessWidget {
  const TrendCard({
    super.key,
    required this.all,
    required this.days,
    required this.goal,
    required this.now,
  });

  final List<FocusSession> all;
  final int days;
  final int goal;
  final DateTime now;

  int _total(List<FocusSession> sessions) =>
      sessions.fold(0, (sum, s) => sum + s.minutes);

  @override
  Widget build(BuildContext context) {
    final total = _total(sessionsWithin(all, now, days));
    final before = _total(
      sessionsWithin(all, DateTime(now.year, now.month, now.day - days), days),
    );
    DateTime day(int i) =>
        DateTime(now.year, now.month, now.day - days + 1 + i);
    final minutes = [for (var i = 0; i < days; i++) minutesOn(all, day(i))];
    final reached = minutes.where((m) => m >= goal).length;
    final change = before == 0 ? null : (total - before) / before;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  formatMinutes(total),
                  style: context.text.displaySmall,
                ),
              ),
              if (change != null)
                Pill(
                  '${change >= 0 ? '+' : ''}${Fmt.percent(change)}',
                  icon: change >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: change >= 0 ? restColor : const Color(0xFFEAB308),
                ),
            ],
          ),
          Text(
            'Goal reached on $reached of $days days',
            style: context.text.bodyMedium?.copyWith(color: context.muted),
          ),
          const SizedBox(height: Gap.lg),
          if (days == 7)
            BarChart(
              height: 150,
              format: (v) => v == 0 ? '' : formatMinutes(v.toInt()),
              points: [
                for (final (i, m) in minutes.indexed)
                  ChartPoint(
                    Fmt.pattern('E', day(i)),
                    m.toDouble(),
                    color: m >= goal
                        ? context.colors.primary
                        : context.colors.primary.withValues(alpha: 0.4),
                  ),
              ],
            )
          else
            LineChart(
              height: 130,
              values: [for (final m in minutes) m.toDouble()],
              labels: [
                Fmt.dayMonth(day(0)),
                Fmt.dayMonth(day(days ~/ 2)),
                'Today',
              ],
            ),
        ],
      ),
    );
  }
}

class ProjectSplit extends StatelessWidget {
  const ProjectSplit({super.key, required this.sessions});

  final List<FocusSession> sessions;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<CollectionCubit<FocusTask>>();
    final projects = context.watch<CollectionCubit<Project>>();
    final minutes = <Project?, int>{};
    for (final s in sessions) {
      final project = projects.byId(
        tasks.byId(s.taskId ?? '')?.projectId ?? '',
      );
      minutes[project] = (minutes[project] ?? 0) + s.minutes;
    }
    final entries = minutes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);
    if (total == 0) {
      return const AppCard(child: Text('No focus in this period.'));
    }
    Color color(Project? p) => Color(p?.color ?? 0xFF94A3B8);
    return AppCard(
      child: Row(
        children: [
          DonutChart(
            size: 112,
            thickness: 16,
            center: Text(
              '${entries.length}',
              style: context.text.headlineSmall,
            ),
            points: [
              for (final e in entries)
                ChartPoint(
                  e.key?.name ?? 'Other',
                  e.value.toDouble(),
                  color: color(e.key),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (final e in entries)
                  InkWell(
                    onTap: e.key == null
                        ? null
                        : () => context.push<void>(
                            ProjectPage(projectId: e.key!.id),
                          ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color(e.key),
                            ),
                          ),
                          const SizedBox(width: Gap.sm),
                          Expanded(
                            child: Text(
                              e.key?.name ?? 'Other',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            formatMinutes(e.value),
                            style: context.text.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DistractionCard extends StatelessWidget {
  const DistractionCard({super.key, required this.sessions});

  final List<FocusSession> sessions;

  @override
  Widget build(BuildContext context) {
    final counts = distractionCounts(sessions);
    if (counts.isEmpty) {
      return const AppCard(
        child: Text('No distractions noted. Keep it that way.'),
      );
    }
    final most = counts.first.$2;
    final total = counts.fold<int>(0, (sum, c) => sum + c.$2);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${(total / sessions.length).toStringAsFixed(1)} per session on average',
            style: context.text.bodyLarge,
          ),
          for (final (reason, count) in counts)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Row(
                children: [
                  Icon(reason.icon, size: 18, color: context.muted),
                  const SizedBox(width: Gap.sm),
                  SizedBox(
                    width: 104,
                    child: Text(
                      reason.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: count / most,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFFEAB308),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text(
                      '$count',
                      textAlign: TextAlign.end,
                      style: context.text.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
