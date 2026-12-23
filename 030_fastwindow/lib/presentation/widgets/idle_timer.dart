import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/fast_stats.dart';
import '../../domain/schedule.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/safety_page.dart';
import '../pages/start_sheet.dart';
import 'fast_context.dart';
import 'fast_ring.dart';

/// Eating window with the next planned fast.
class IdleTimer extends StatelessWidget {
  const IdleTimer({super.key, required this.fasts, required this.now});

  final List<Fast> fasts;
  final DateTime now;

  /// Shows the safety page once, then runs [action].
  Future<void> _guard(BuildContext context, VoidCallback action) async {
    final prefs = context.read<PrefsCubit>();
    if (!prefs.state.hasReadSafety) {
      final accepted = await context.push<bool>(const SafetyPage()) ?? false;
      if (!accepted || !context.mounted) return;
      prefs.confirmSafety();
    }
    action();
  }

  Future<void> _start(BuildContext context, int hours) => context
      .read<CollectionCubit<Fast>>()
      .add(Fast(id: newId(), goalHours: hours, start: DateTime.now()));

  @override
  Widget build(BuildContext context) {
    final schedule = context.schedule;
    final missed = currentPlanned(schedule, now);
    final next = nextPlanned(schedule, now);
    final last = completedFasts(fasts).firstOrNull;
    final hours = missed?.hours ?? next?.hours ?? FastingPlan.classic.fastHours;
    final since = last == null ? null : now.difference(last.end!);
    final left = next?.start.difference(now);
    final progress = since == null || next == null || left == null
        ? 0.0
        : since.inSeconds / (since + left).inSeconds;
    return Column(
      children: [
        Text(
          missed != null ? 'Ready when you are' : 'Eating window',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 18),
        FastRing(
          progress: progress,
          isEating: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                missed != null
                    ? 'Planned since'
                    : left == null
                    ? 'No fast planned'
                    : 'Next fast in',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
              Text(
                missed != null
                    ? Fmt.time(missed.start)
                    : left == null
                    ? '--'
                    : left.inHours >= 24
                    ? Fmt.pattern('EEE HH:mm', next!.start)
                    : Fmt.clock(left),
                style: context.text.displaySmall,
              ),
              if (since != null)
                Text(
                  'Last fast ended ${since.inHours}h ago',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _guard(context, () => _start(context, hours)),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text('Start $hours hour fast'),
          ),
        ),
        TextButton(
          onPressed: () => _guard(
            context,
            () => context.sheet<void>((_) => StartSheet(hours: hours)),
          ),
          child: const Text('Started earlier or another length?'),
        ),
      ],
    );
  }
}
