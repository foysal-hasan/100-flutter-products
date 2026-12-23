import 'package:mathsprint/core/core.dart';

import '../../domain/run.dart';
import '../cubits/run_cubit.dart';
import 'style.dart';

/// Time left in a sprint, time used in a marathon, count otherwise.
class RunClock extends StatelessWidget {
  const RunClock({super.key, required this.config, required this.state});

  final RunConfig config;
  final RunState state;

  @override
  Widget build(BuildContext context) {
    final leftMs = config.limitSeconds * 1000 - state.elapsedMs;
    final isLate = config.isTimed && leftMs <= 10000;
    final text = config.isTimed
        ? '${(leftMs / 1000).ceil()}'
        : config.kind == RunKind.practice
        ? '${state.open.length} left'
        : config.kind == RunKind.survival
        ? '${state.correct}'
        : raceTime(state.elapsedMs);
    return Text(
      text,
      semanticsLabel: config.isTimed ? '$text seconds left' : text,
      style: context.text.headlineSmall?.copyWith(
        color: isLate ? context.colors.primary : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// Countdown, then the problem with the typed answer and feedback.
class ProblemBoard extends StatelessWidget {
  const ProblemBoard({super.key, required this.state});

  final RunState state;

  @override
  Widget build(BuildContext context) {
    if (state.countdownMs > 0) {
      return Center(
        child: Text(
          '${(state.countdownMs / 700).ceil()}',
          style: context.text.displayLarge?.copyWith(
            fontSize: 150,
            color: context.colors.primary,
          ),
        ),
      );
    }
    final problem = state.problem;
    final input = state.input.isEmpty ? '' : state.input;
    final hasGap = problem.text.contains('?');
    final style = context.text.displayLarge?.copyWith(
      fontSize: 64,
      letterSpacing: -2,
    );
    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: state.isShowingMiss
                  ? Column(
                      children: [
                        Text(problem.solved, style: style),
                        Text(
                          'You typed ${state.last!.given}',
                          style: context.text.titleLarge?.copyWith(
                            color: context.colors.error,
                          ),
                        ),
                      ],
                    )
                  : hasGap
                  ? _GapProblem(text: problem.text, input: input, style: style)
                  : Row(
                      children: [
                        Text('${problem.text} = ', style: style),
                        _AnswerBox(input: input, style: style),
                      ],
                    ),
            ),
          ),
        ),
        SizedBox(height: 34, child: _Feedback(state: state)),
      ],
    );
  }
}

class _GapProblem extends StatelessWidget {
  const _GapProblem({
    required this.text,
    required this.input,
    required this.style,
  });

  final String text;
  final String input;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final [before, after] = text.split('?');
    return Row(
      children: [
        Text(before, style: style),
        _AnswerBox(input: input, style: style),
        Text(after, style: style),
      ],
    );
  }
}

class _AnswerBox extends StatelessWidget {
  const _AnswerBox({required this.input, required this.style});

  final String input;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 76),
    padding: const EdgeInsets.symmetric(horizontal: 10),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      input.isEmpty ? ' ' : input,
      style: style?.copyWith(
        color: context.colors.brightness == Brightness.dark
            ? const Color(0xFF8FB3FF)
            : context.colors.tertiary,
      ),
    ),
  );
}

/// Result of the previous answer.
class _Feedback extends StatelessWidget {
  const _Feedback({required this.state});

  final RunState state;

  @override
  Widget build(BuildContext context) {
    final last = state.last;
    if (last == null || state.isShowingMiss) return const SizedBox.shrink();
    final color = last.isCorrect ? goodGreen : context.colors.error;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        Icon(
          last.isCorrect ? Icons.check_rounded : Icons.close_rounded,
          size: 20,
          color: color,
        ),
        Text(
          last.problem.solved,
          style: context.text.titleMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}
