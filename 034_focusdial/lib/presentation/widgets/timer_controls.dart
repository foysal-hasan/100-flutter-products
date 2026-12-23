import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/timer_cubit.dart';
import 'visuals.dart';

class TimerControls extends StatelessWidget {
  const TimerControls({super.key});

  Future<void> _reset(BuildContext context) async {
    final timer = context.read<TimerCubit>();
    final state = timer.state;
    if (state.isFocus && state.elapsed.inMinutes >= 1) {
      final confirmed = await context.confirm(
        title: 'Discard this round?',
        message:
            'The ${state.elapsed.inMinutes} minutes so far are not logged. '
            'Use "End" to keep them.',
        action: 'Discard',
      );
      if (!confirmed) return;
    }
    timer.reset();
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerCubit>();
    final state = timer.state;
    final color = state.phase.color(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              icon: Icons.replay_rounded,
              label: 'Reset',
              onPressed: state.untouched && state.completedRounds == 0
                  ? null
                  : () => _reset(context),
            ),
            const SizedBox(width: Gap.xl),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(148, 60),
                backgroundColor: color,
                foregroundColor: state.isFocus
                    ? context.colors.onPrimary
                    : const Color(0xFF06302B),
              ),
              onPressed: timer.toggle,
              icon: Icon(
                state.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 28,
              ),
              label: Text(
                state.running
                    ? 'Pause'
                    : state.untouched
                    ? 'Start'
                    : 'Resume',
              ),
            ),
            const SizedBox(width: Gap.xl),
            _RoundButton(
              icon: state.isFocus
                  ? Icons.stop_rounded
                  : Icons.skip_next_rounded,
              label: state.isFocus ? 'End' : 'Skip',
              onPressed: state.isFocus && state.untouched
                  ? null
                  : () {
                      final session = timer.finish();
                      if (state.isFocus && session == null) {
                        context.toast('Rounds under a minute are not logged');
                      }
                    },
            ),
          ],
        ),
        if (state.isFocus && !state.untouched)
          Padding(
            padding: const EdgeInsets.only(top: Gap.lg),
            child: _DistractionButton(count: state.distractions.length),
          ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.outlined(
        tooltip: label,
        onPressed: onPressed,
        icon: Icon(icon),
      ),
      ExcludeSemantics(
        child: Text(
          label,
          style: context.text.labelSmall?.copyWith(color: context.muted),
        ),
      ),
    ],
  );
}

/// Notes an interruption in two taps and returns to work.
class _DistractionButton extends StatelessWidget {
  const _DistractionButton({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => PopupMenuButton<DistractionReason>(
    tooltip: 'Note a distraction',
    onSelected: (reason) {
      context.read<TimerCubit>().addDistraction(reason);
      context.toast('Noted. Back to it.');
    },
    itemBuilder: (_) => [
      for (final reason in DistractionReason.values)
        PopupMenuItem(
          value: reason,
          child: Row(
            children: [
              Icon(reason.icon, size: 20),
              const SizedBox(width: Gap.md),
              Text(reason.label),
            ],
          ),
        ),
    ],
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Gap.sm,
        children: [
          const Icon(Icons.bolt_rounded, size: 18),
          Text(
            count == 0
                ? 'Got distracted?'
                : '$count ${count == 1 ? 'distraction' : 'distractions'}',
            style: context.text.labelLarge,
          ),
        ],
      ),
    ),
  );
}
