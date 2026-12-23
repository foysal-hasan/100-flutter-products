import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/race.dart';
import '../../domain/run.dart';
import '../../domain/run_stats.dart';
import '../pages/race_page.dart';
import '../pages/shoe_page.dart';
import 'metric.dart';
import 'run_context.dart';

/// Progress towards the weekly goal with a bar per day.
class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.runs});

  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final now = DateTime.now();
    final start = weekStart(now, prefs.firstDay);
    final days = weekDays(runs, start);
    final km = days.fold<double>(0, (a, b) => a + b);
    final left = prefs.weeklyGoalKm - km;
    final streak = weekStreak(runs, now, prefs.firstDay);
    return AppCard(
      onTap: () => AppShell.goTo(context, 3),
      child: Column(
        children: [
          Row(
            children: [
              ProgressRing(
                value: prefs.weeklyGoalKm == 0 ? 0 : km / prefs.weeklyGoalKm,
                size: 76,
                thickness: 9,
                child: Text(
                  Fmt.percent(km / prefs.weeklyGoalKm),
                  style: context.text.titleSmall,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${prefs.unit.fromKm(km).toStringAsFixed(1)} of ${prefs.unit.distance(prefs.weeklyGoalKm, decimals: 0)}',
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      left > 0
                          ? '${prefs.unit.distance(left)} to go this week'
                          : 'Weekly goal reached',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (streak > 1) ...[
                      const SizedBox(height: 6),
                      Pill(
                        '$streak week streak',
                        icon: Icons.local_fire_department_rounded,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BarChart(
            height: 96,
            highlight: now.dateOnly.difference(start).inHours ~/ 23,
            format: (v) =>
                v == 0 ? '' : prefs.unit.fromKm(v).toStringAsFixed(1),
            points: [
              for (final (i, value) in days.indexed)
                ChartPoint(
                  Fmt.pattern(
                    'E',
                    DateTime(start.year, start.month, start.day + i),
                  ),
                  value,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class RaceCountdownCard extends StatelessWidget {
  const RaceCountdownCard({super.key, required this.race});

  final Race race;

  @override
  Widget build(BuildContext context) {
    final days = race.daysLeft(DateTime.now());
    return InfoRow(
      onTap: () => context.push<void>(RacePage(raceId: race.id)),
      leading: Container(
        width: 56,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: context.colors.tertiary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              '$days',
              style: context.text.titleLarge?.copyWith(
                color: context.colors.onTertiary,
                height: 1.1,
              ),
            ),
            Text(
              days == 1 ? 'day' : 'days',
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onTertiary,
              ),
            ),
          ],
        ),
      ),
      title: race.name,
      subtitle:
          'Target ${Fmt.clock(Duration(seconds: race.targetSeconds))}, ${context.prefs.unit.pace(race.targetPace)}',
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

class ShoeAlertCard extends StatelessWidget {
  const ShoeAlertCard({super.key, required this.shoe, required this.km});

  final Shoe shoe;
  final double km;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    return InfoRow(
      onTap: () => context.push<void>(ShoePage(shoeId: shoe.id)),
      leading: TintedIcon(
        color: Color(shoe.color),
        icon: Icons.do_not_step_rounded,
      ),
      title: '${shoe.name}: ${shoeWear(shoe, km).label.toLowerCase()}',
      subtitle:
          '${unit.distance(km, decimals: 0)} of ${unit.distance(shoe.limitKm, decimals: 0)} used',
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

/// Tinted square behind an icon.
class TintedIcon extends StatelessWidget {
  const TintedIcon({super.key, required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color),
  );
}
