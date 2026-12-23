import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../../domain/schedule.dart';
import '../cubits/sleep_cubits.dart';
import '../pages/routine_page.dart';
import '../pages/sleep_mode_page.dart';
import 'moon.dart';

/// The plan for tonight, or the running sleep session.
class TonightCard extends StatelessWidget {
  const TonightCard({super.key});

  void _goToBed(BuildContext context) {
    context.read<SleepSessionCubit>().start();
    context.push<void>(const SleepModePage());
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final session = context.watch<SleepSessionCubit>().state;
    final tonight = context.watchTonight();
    if (session != null) {
      return AppCard(
        onTap: () => context.push<void>(const SleepModePage()),
        child: Row(
          children: [
            Icon(Icons.bedtime_rounded, color: context.amber),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sleep mode is on', style: context.text.titleMedium),
                  Text(
                    'In bed since ${Fmt.time(session)}. Tap when you wake up.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final late = tonight.isLate(now);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            late ? 'Past your bedtime' : 'Tonight',
            style: context.text.labelLarge?.copyWith(color: context.amber),
          ),
          const SizedBox(height: 2),
          Text(
            late
                ? 'You can still get ${hoursMinutes(tonight.stillPossible(now))}'
                : 'In bed by ${Fmt.time(tonight.bedtime)}',
            style: context.text.headlineSmall,
          ),
          if (tonight.extraMinutes > 0 && !late)
            Text(
              'Includes ${tonight.extraMinutes} min to pay back sleep debt',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: Gap.lg),
          _Timeline(tonight),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push<void>(const RoutinePage()),
                  child: const Text('Wind down'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => _goToBed(context),
                  child: const Text('Go to bed'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.tonight);

  final Tonight tonight;

  @override
  Widget build(BuildContext context) {
    final points = [
      (Icons.self_improvement_rounded, 'Wind down', tonight.windDown),
      (Icons.bedtime_rounded, 'Bed', tonight.bedtime),
      (Icons.wb_sunny_rounded, 'Wake', tonight.wake),
    ];
    return Row(
      children: [
        for (final (i, (icon, label, time)) in points.indexed) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.fromLTRB(4, 0, 4, 34),
                color: context.colors.outlineVariant,
              ),
            ),
          Column(
            children: [
              Icon(icon, size: 22, color: context.colors.primary),
              const SizedBox(height: 4),
              Text(Fmt.time(time), style: context.text.titleSmall),
              Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
