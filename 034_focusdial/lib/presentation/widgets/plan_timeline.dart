import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/plan.dart';
import '../cubits/timer_cubit.dart';
import 'block_form.dart';
import 'visuals.dart';

/// Blocks of a day in order, with the free time between them.
class PlanTimeline extends StatelessWidget {
  const PlanTimeline({
    super.key,
    required this.blocks,
    required this.done,
    required this.isPast,
    this.nowMinute,
  });

  final List<PlanBlock> blocks;
  final Map<String, int> done;
  final bool isPast;

  /// Set when showing today.
  final int? nowMinute;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, block) in blocks.indexed) ...[
        if (i > 0 && block.start - blocks[i - 1].end >= 15)
          _GapRow(minutes: block.start - blocks[i - 1].end)
        else if (i > 0)
          const SizedBox(height: Gap.sm),
        _BlockRow(
          block: block,
          done: done[block.id]!,
          isPast: isPast || nowMinute != null && nowMinute! > block.end,
          canStart: nowMinute != null,
        ),
      ],
    ],
  );
}

class _GapRow extends StatelessWidget {
  const _GapRow({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(64, 8, 0, 8),
    child: Text(
      '${formatMinutes(minutes)} free',
      style: context.text.bodySmall?.copyWith(color: context.muted),
    ),
  );
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({
    required this.block,
    required this.done,
    required this.isPast,
    required this.canStart,
  });

  final PlanBlock block;
  final int done;
  final bool isPast;
  final bool canStart;

  Future<void> _start(BuildContext context) async {
    final timer = context.read<TimerCubit>();
    final preset =
        context.read<CollectionCubit<TimerPreset>>().byId(block.presetId) ??
        timer.state.preset;
    if (!timer.state.untouched) {
      return context.toast('Finish the running phase first');
    }
    timer
      ..selectPreset(preset)
      ..linkTask(block.taskId)
      ..start();
    AppShell.goTo(context, 0);
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<CollectionCubit<FocusTask>>().byId(block.taskId);
    final project = context.projectOf(block.taskId);
    final color = Color(project?.color ?? 0xFF94A3B8);
    final finished = done >= block.rounds;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 64,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatClock(block.start), style: context.text.titleMedium),
                Text(
                  formatClock(block.end),
                  style: context.text.bodySmall?.copyWith(color: context.muted),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            onTap: () => context.sheet<void>(
              (_) => BlockForm(day: block.day, block: block),
            ),
            child: Container(
              constraints: BoxConstraints(
                minHeight: (block.length * 0.8).clamp(76, 150),
              ),
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: color, width: 5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          task?.title ?? 'Deleted task',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          spacing: 5,
                          children: [
                            for (var i = 0; i < block.rounds; i++)
                              Container(
                                width: 18,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: i < done
                                      ? color
                                      : context.colors.outlineVariant,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                finished
                                    ? 'Done'
                                    : isPast
                                    ? 'Missed ${block.rounds - done}'
                                    : '${block.rounds - done} to go',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall?.copyWith(
                                  color: context.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (canStart && !finished && task != null)
                    IconButton(
                      tooltip: 'Start ${task.title}',
                      onPressed: () => _start(context),
                      icon: Icon(
                        Icons.play_circle_fill_rounded,
                        size: 34,
                        color: context.colors.primary,
                      ),
                    ),
                  if (finished)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.check_circle_rounded, color: restColor),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
