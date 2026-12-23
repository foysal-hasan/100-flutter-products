import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../pages/adjust_sheet.dart';
import '../pages/fast_form_page.dart';
import 'fast_context.dart';
import 'fast_ring.dart';

/// Running fast: elapsed time, time left, start and goal.
class ActiveTimer extends StatelessWidget {
  const ActiveTimer({super.key, required this.fast, required this.now});

  final Fast fast;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final elapsed = fast.elapsed(now);
    final reached = fast.reachedGoal(now);
    final left = fast.goalTime.difference(now);
    final showsSeconds = context.prefs.showsSeconds;
    String clock(Duration value) =>
        showsSeconds ? Fmt.clock(value) : formatHours(value);
    return Column(
      children: [
        Text(stageFor(elapsed), style: context.text.titleLarge),
        const SizedBox(height: 18),
        FastRing(
          progress: fast.progress(now),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                reached ? 'Goal reached' : 'Fasting',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              Text(clock(elapsed), style: context.text.displaySmall),
              Text(
                reached ? '${clock(-left)} over' : '${clock(left)} left',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (elapsed.inHours >= longFastHours) ...[
          const _LongFastNote(),
          const SizedBox(height: 14),
        ],
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          onTap: () => context.sheet<void>((_) => AdjustSheet(fast: fast)),
          child: Row(
            children: [
              for (final (label, time) in [
                ('Started', fast.start),
                ('${fast.goalHours} h goal', fast.goalTime),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: context.text.bodySmall),
                      Text(
                        Fmt.pattern('EEE HH:mm', time),
                        style: context.text.titleMedium,
                      ),
                    ],
                  ),
                ),
              IconButton(
                tooltip: 'Adjust fast',
                onPressed: () =>
                    context.sheet<void>((_) => AdjustSheet(fast: fast)),
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.push<void>(FastFormPage.finish(fast)),
            child: Text(reached ? 'End fast' : 'End fast early'),
          ),
        ),
      ],
    );
  }
}

class _LongFastNote extends StatelessWidget {
  const _LongFastNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.error.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      'This is longer than any plan here. If you already ate, end the fast and set the right time. Stop if you feel unwell.',
      style: context.text.bodyMedium,
    ),
  );
}
