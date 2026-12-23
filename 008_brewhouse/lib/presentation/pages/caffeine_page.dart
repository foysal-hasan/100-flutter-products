import 'package:brewhouse/core/core.dart';

import '../../domain/caffeine.dart';
import '../../domain/clock.dart';
import '../../domain/pickup_order.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';

/// Compact summary shown on the home tab.
class CaffeineTile extends StatelessWidget {
  const CaffeineTile({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final log = CaffeineLog.from(
      context.watch<CollectionCubit<PickupOrder>>().items,
      now,
    );
    final limit = context.select((PreferencesCubit c) => c.state.caffeineLimit);
    final today = log.totalOn(now);
    return AppCard(
      onTap: () => context.push<void>(const CaffeinePage()),
      child: Row(
        spacing: Gap.lg,
        children: [
          ProgressRing(
            size: 56,
            thickness: 6,
            value: today / limit,
            color: today > limit
                ? context.colors.error
                : context.colors.tertiary,
            child: Icon(
              Icons.bolt_rounded,
              color: context.colors.primary,
              size: 22,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$today mg today', style: context.text.titleMedium),
                Text(
                  today > limit
                      ? 'Over your limit of $limit mg'
                      : '${limit - today} mg left of your daily limit',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class CaffeinePage extends StatelessWidget {
  const CaffeinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final log = CaffeineLog.from(
      context.watch<CollectionCubit<PickupOrder>>().items,
      now,
    );
    final limit = context.select((PreferencesCubit c) => c.state.caffeineLimit);
    final calm = log.calmAt(now);
    final start = DateTime(now.year, now.month, now.day, 6);
    final today = log.on(now);
    final week = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Caffeine')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${log.levelAt(now).round()} mg',
                  style: context.text.displaySmall,
                ),
                Text(
                  calm == null
                      ? 'Active now. Low enough for a good sleep.'
                      : 'Active now. Low enough for sleep around '
                            '${Fmt.time(calm)}.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                LineChart(
                  height: 120,
                  values: [
                    for (var i = 0; i <= 36; i++)
                      log.levelAt(start.add(Duration(minutes: i * 30))),
                  ],
                  labels: const ['06', '09', '12', '15', '18', '21', '24'],
                ),
              ],
            ),
          ),
          const SectionHeader('Last seven days'),
          AppCard(
            child: BarChart(
              height: 150,
              highlight: 6,
              format: (v) => '${v.round()}',
              points: [
                for (final day in week)
                  ChartPoint(
                    Fmt.pattern('E', day),
                    log.totalOn(day).toDouble(),
                    color: log.totalOn(day) > limit
                        ? context.colors.error
                        : null,
                  ),
              ],
            ),
          ),
          const SectionHeader('Daily limit'),
          ChoiceChips<int>(
            values: PreferencesCubit.caffeineLimits,
            selected: limit,
            labelOf: (v) => '$v mg',
            onSelected: context.read<PreferencesCubit>().setCaffeineLimit,
          ),
          const SectionHeader('Today'),
          if (today.isEmpty)
            Text(
              'Nothing yet. Collected drinks are counted automatically.',
              style: context.text.bodyMedium,
            ),
          for (final intake in today)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(intake.name),
              subtitle: Text(Fmt.time(intake.at)),
              trailing: Text('${intake.mg} mg', style: context.text.titleSmall),
            ),
          const SizedBox(height: Gap.md),
          Text(
            'Based on a five hour half-life and one cup per line in your '
            'order. ${countLabel(log.intakes.length, 'drink')} counted so far. '
            'An estimate, not medical advice.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
