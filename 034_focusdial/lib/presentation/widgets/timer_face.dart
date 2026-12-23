import 'package:focusdial/core/core.dart';

import '../../domain/timer.dart';
import '../cubits/timer_cubit.dart';
import 'dial.dart';
import 'visuals.dart';

/// The dial with clock and round markers, bound to the running timer.
class TimerFace extends StatelessWidget {
  const TimerFace({super.key, this.adjustable = false});

  /// Lets the user turn the dial while nothing is running.
  final bool adjustable;

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerCubit>();
    final state = timer.state;
    final color = state.phase.color(context);
    final minutes = state.length == null
        ? state.elapsed.inSeconds / 60 % 60
        : state.remaining.inMilliseconds / 60000;
    final canTurn =
        adjustable &&
        state.untouched &&
        state.isFocus &&
        state.length != null &&
        state.length!.inMinutes <= 60;
    return Dial(
      minutes: minutes,
      color: color,
      onTurn: canTurn ? timer.setMinutes : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            state.running
                ? state.phase.label
                : state.untouched
                ? (canTurn ? 'Turn to set' : state.phase.label)
                : 'Paused',
            style: context.text.labelLarge?.copyWith(color: context.muted),
          ),
          Text(
            Fmt.clock(state.display),
            style: context.text.displayLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          RoundMarkers(state: state, color: color),
        ],
      ),
    );
  }
}

/// One dot per round of the cycle; finished rounds are filled.
class RoundMarkers extends StatelessWidget {
  const RoundMarkers({super.key, required this.state, required this.color});

  final TimerState state;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final rounds = state.preset.rounds;
    final done = state.completedRounds;
    // The full row stays visible during the long break that rewards it.
    final filled = done > 0 && done % rounds == 0 && !state.isFocus
        ? rounds
        : done % rounds;
    return Semantics(
      label: '$filled of $rounds rounds',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: [
          for (var i = 0; i < rounds; i++)
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < filled ? color : null,
                border: Border.all(color: color, width: 1.5),
              ),
            ),
        ],
      ),
    );
  }
}
