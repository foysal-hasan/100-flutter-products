import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import 'hypnogram.dart';
import 'moon.dart';

/// Moonlit summary of one night.
class NightHero extends StatelessWidget {
  const NightHero(this.night, {super.key, this.onTap});

  final Night night;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.white;
    final score = night.scoreFor(context.plan.goalHours);
    return GestureDetector(
      onTap: onTap,
      child: NightSky(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Fmt.weekday(night.wakeTime),
                      style: context.text.labelLarge?.copyWith(
                        color: const Color(0xFFF2C879),
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hoursMinutes(night.asleep),
                        style: context.text.displaySmall?.copyWith(color: ink),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Fmt.time(night.bedtime)} to ${Fmt.time(night.wakeTime)}',
                      style: context.text.titleSmall?.copyWith(color: ink),
                    ),
                    const SizedBox(height: Gap.md),
                    RatingStars(night.quality.toDouble(), size: 18),
                  ],
                ),
              ),
              const SizedBox(width: Gap.md),
              Column(
                children: [
                  CustomPaint(
                    size: const Size.square(104),
                    painter: MoonPainter(
                      Moon.phaseFor(score),
                      lit: const Color(0xFFF2C879),
                      shade: ink.withValues(alpha: 0.12),
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                  Text(
                    'Score $score',
                    style: context.text.titleSmall?.copyWith(color: ink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stage chart, key figures, factors and note.
class NightDetails extends StatelessWidget {
  const NightDetails(this.night, {super.key});

  final Night night;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: 10,
        children: [
          for (final (label, value) in [
            ('Efficiency', Fmt.percent(night.efficiency)),
            ('To fall asleep', '${night.latency} min'),
            (
              'Woke up',
              night.awakenings == 0
                  ? 'Never'
                  : '${night.awakenings}x, ${night.awakeMinutes}m',
            ),
          ])
            Expanded(
              child: StatTile(label: label, value: value),
            ),
        ],
      ),
      if (night.factors.isNotEmpty) ...[
        const SizedBox(height: Gap.lg),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [for (final f in night.factors) FactorPill(f)],
        ),
      ],
      if (night.note.isNotEmpty) ...[
        const SizedBox(height: Gap.lg),
        Text(night.note, style: context.text.bodyLarge),
      ],
      const SectionHeader('Sleep stages'),
      AppCard(
        child: Column(
          children: [
            Hypnogram(night: night),
            const SizedBox(height: Gap.lg),
            Wrap(
              spacing: Gap.lg,
              runSpacing: Gap.sm,
              children: [
                for (final stage in SleepStage.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Icon(Icons.circle, size: 11, color: stageColor(stage)),
                      Text(
                        '${stage.label} ${hoursMinutes(night.timeIn(stage))}',
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: Gap.sm),
      Text(
        'Estimated from your entries, not measured.',
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

IconData factorIcon(Factor factor) => switch (factor) {
  Factor.caffeine => Icons.coffee_rounded,
  Factor.alcohol => Icons.wine_bar_rounded,
  Factor.screens => Icons.phone_iphone_rounded,
  Factor.lateMeal => Icons.dinner_dining_rounded,
  Factor.stress => Icons.bolt_rounded,
  Factor.noise => Icons.volume_up_rounded,
  Factor.exercise => Icons.directions_run_rounded,
  Factor.reading => Icons.menu_book_rounded,
  Factor.bath => Icons.shower_rounded,
  Factor.coolRoom => Icons.ac_unit_rounded,
};

class FactorPill extends StatelessWidget {
  const FactorPill(this.factor, {super.key});

  final Factor factor;

  @override
  Widget build(BuildContext context) =>
      Pill(factor.label, icon: factorIcon(factor));
}
