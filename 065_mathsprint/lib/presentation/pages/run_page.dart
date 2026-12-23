import 'package:mathsprint/core/core.dart';

import '../../domain/run.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/run_cubit.dart';
import '../cubits/run_recorder.dart';
import '../train_context.dart';
import '../widgets/number_pad.dart';
import '../widgets/run_board.dart';
import '../widgets/track_view.dart';
import 'result_page.dart';

class RunPage extends StatelessWidget {
  const RunPage({super.key, required this.config});

  final RunConfig config;

  @override
  Widget build(BuildContext context) => BlocProvider<RunCubit>(
    create: (context) =>
        RunCubit(config, autoCheck: context.read<PrefsCubit>().state.autoCheck),
    child: _RunView(config: config),
  );
}

class _RunView extends StatelessWidget {
  const _RunView({required this.config});

  final RunConfig config;

  Future<void> _quit(BuildContext context) async {
    final cubit = context.read<RunCubit>()..isPaused = true;
    final leave =
        cubit.state.answers.isEmpty ||
        await context.confirm(
          title: 'Stop this run?',
          message: 'It will not be saved.',
          action: 'Stop',
        );
    if (!context.mounted) return;
    leave ? context.pop<void>() : cubit.isPaused = false;
  }

  void _finish(BuildContext context) {
    final outcome = recordRun(context, context.read<RunCubit>());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultPage(runId: outcome.run.id, outcome: outcome),
      ),
    );
  }

  double _progress(RunState state) => switch (config.kind) {
    RunKind.practice => 1 - state.open.length / config.count,
    _ when config.count > 0 => state.answers.length / config.count,
    _ => state.correct / _finishLine,
  };

  /// Right answers that reach the finish in runs without a fixed length.
  int get _finishLine {
    final best = config.rival?.correct ?? 0;
    return best < 12 ? 15 : best + 3;
  }

  double? _rivalProgress(BuildContext context, RunState state) {
    final rival = config.rival;
    if (rival == null || !context.watch<PrefsCubit>().state.showRival) {
      return null;
    }
    final done = rival.correctAfter(state.elapsedMs);
    return done / (config.count > 0 ? config.count : _finishLine);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<RunCubit, RunState>(
    listenWhen: (before, after) => !before.isFinished && after.isFinished,
    listener: (context, _) => _finish(context),
    builder: (context, state) {
      final cubit = context.read<RunCubit>();
      final player = context.watchPlayer;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _quit(context);
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Stop run',
              onPressed: () => _quit(context),
              icon: const Icon(Icons.close_rounded),
            ),
            titleSpacing: 0,
            title: Text(
              config.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium,
            ),
            actions: [
              Center(
                child: RunClock(config: config, state: state),
              ),
              const SizedBox(width: 20),
            ],
          ),
          body: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                if (player != null)
                  TrackView(
                    player: player,
                    progress: _progress(state),
                    rivalProgress: _rivalProgress(context, state),
                  ),
                Expanded(child: ProblemBoard(state: state)),
                if (state.isShowingMiss)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: cubit.acknowledge,
                      child: const Text('Got it'),
                    ),
                  )
                else
                  NumberPad(
                    isCalculator: context
                        .watch<PrefsCubit>()
                        .state
                        .calculatorPad,
                    onDigit: cubit.type,
                    onErase: cubit.erase,
                    onSubmit: cubit.submit,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
