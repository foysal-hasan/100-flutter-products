import 'package:trailmark/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/trail.dart';
import 'bits.dart';
import 'intro_art.dart';

/// Compares the estimated finish with sunset and offers a safer start.
class DaylightCard extends StatelessWidget {
  const DaylightCard({
    super.key,
    required this.trail,
    required this.start,
    required this.pace,
    required this.margin,
    this.onUseLatest,
  });

  final Trail trail;
  final DateTime start;
  final Pace pace;
  final Duration margin;
  final ValueChanged<DateTime>? onUseLatest;

  @override
  Widget build(BuildContext context) {
    final plan = PlannedHike(id: '', trailId: trail.id, start: start);
    final sun = daylight(start);
    final finish = plan.finish(trail, pace);
    final risk = plan.lightRisk(trail, pace, margin);
    final latest = PlannedHike.latestStart(trail, start, pace, margin);
    double share(DateTime t) =>
        t.difference(sun.sunrise).inMinutes /
        sun.sunset.difference(sun.sunrise).inMinutes;
    final tone = switch (risk) {
      LightRisk.fine => context.colors.primary,
      LightRisk.tight => const Color(0xFFD97706),
      LightRisk.dark => context.colors.error,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 112,
                height: 62,
                child: CustomPaint(
                  painter: SunArcPainter(
                    from: share(start),
                    to: share(finish),
                    track: context.colors.outlineVariant,
                    walk: tone,
                    sun: context.colors.tertiary,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Back at ${Fmt.time(finish)}',
                      style: context.text.titleLarge,
                    ),
                    Text(switch (risk) {
                      LightRisk.fine => 'Plenty of daylight',
                      LightRisk.tight => 'Cutting it close',
                      LightRisk.dark => 'You would finish in the dark',
                    }, style: context.text.bodyMedium?.copyWith(color: tone)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoRow(
            'Sunrise and sunset',
            '${Fmt.time(sun.sunrise)}, ${Fmt.time(sun.sunset)}',
          ),
          InfoRow('Latest safe start', Fmt.time(latest)),
          if (risk != LightRisk.fine && onUseLatest != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: latest.isBefore(sun.sunrise)
                    ? null
                    : () => onUseLatest!(latest),
                child: Text(
                  latest.isBefore(sun.sunrise)
                      ? 'Too long for this day'
                      : 'Start at ${Fmt.time(latest)}',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
