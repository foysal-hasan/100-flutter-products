import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/kitchen_timer.dart';
import '../cubits/timers_cubit.dart';
import 'ticker_builder.dart';

/// Every running, paused and finished timer. Empty when there are none.
class TimerBar extends StatelessWidget {
  const TimerBar({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final timers = context.watch<TimersCubit>().state;
    if (timers.isEmpty) return const SizedBox.shrink();
    return TickerBuilder(
      enabled: timers.any((t) => t.isRunning),
      builder: (context) => Padding(
        padding: padding,
        child: Column(
          spacing: Gap.sm,
          children: [for (final t in timers) _TimerRow(t)],
        ),
      ),
    );
  }
}

class _TimerRow extends StatelessWidget {
  const _TimerRow(this.timer);

  final KitchenTimer timer;

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final done = timer.isDoneAt(now);
    final cubit = context.read<TimersCubit>();
    final tone = done ? context.colors.error : context.colors.tertiary;
    return AppCard(
      color: Color.alphaBlend(
        tone.withValues(alpha: 0.12),
        context.colors.surfaceContainerLow,
      ),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      child: Row(
        children: [
          Icon(
            done ? Icons.notifications_active_rounded : Icons.timer_outlined,
            color: tone,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              timer.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium,
            ),
          ),
          const SizedBox(width: Gap.sm),
          Text(
            done ? 'Done' : Fmt.clock(timer.leftAt(now)),
            style: context.text.titleMedium?.copyWith(color: tone),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 40),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            onPressed: () => cubit.extend(timer.id),
            child: const Text('+1 min'),
          ),
          if (!done)
            IconButton(
              tooltip: timer.isRunning ? 'Pause timer' : 'Resume timer',
              visualDensity: VisualDensity.compact,
              onPressed: () => timer.isRunning
                  ? cubit.pause(timer.id)
                  : cubit.resume(timer.id),
              icon: Icon(
                timer.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
          IconButton(
            tooltip: 'Dismiss timer',
            visualDensity: VisualDensity.compact,
            onPressed: () => cubit.remove(timer.id),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
