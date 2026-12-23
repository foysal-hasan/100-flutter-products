import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../../domain/progress.dart';
import '../cubits/recorder.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/sprint_cubit.dart';
import '../dojo_context.dart';
import '../widgets/code_block.dart';
import '../widgets/option_tile.dart';

class SprintPage extends StatelessWidget {
  const SprintPage({super.key, required this.katas, required this.track});

  final List<Kata> katas;
  final String track;

  @override
  Widget build(BuildContext context) => BlocProvider<SprintCubit>(
    create: (context) => SprintCubit(
      katas: katas,
      track: track,
      seconds: context.read<DojoSettingsCubit>().state.sprintSeconds,
      recorder: Recorder.of(context),
      results: context.read<CollectionCubit<SprintResult>>(),
    ),
    child: BlocBuilder<SprintCubit, SprintState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          leading: CloseButton(onPressed: () => context.pop<void>()),
          title: Text(state.isFinished ? 'Time is up' : track),
          actions: [
            if (!state.isFinished)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${state.secondsLeft}s',
                  style: context.text.headlineSmall?.copyWith(
                    color: state.secondsLeft <= 10
                        ? context.colors.error
                        : context.pass,
                  ),
                ),
              ),
          ],
        ),
        body: state.isFinished
            ? _Finish(state: state, katas: katas, track: track)
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Row(
                    children: [
                      Pill(
                        state.kata.track,
                        color: context.trackColor(state.kata.track),
                      ),
                      const Spacer(),
                      Text(
                        '${state.correct} right of ${state.total}',
                        style: context.text.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(state.kata.prompt, style: context.text.titleLarge),
                  const SizedBox(height: 10),
                  CodeBlock(state.kata.code, language: state.kata.track),
                  const SizedBox(height: 14),
                  for (final option in state.options)
                    OptionTile(
                      label: option,
                      isAnswer: option == state.kata.answer,
                      isChosen: option == state.choice,
                      isRevealed: state.choice != null,
                      onTap: () => context.read<SprintCubit>().choose(option),
                    ),
                ],
              ),
      ),
    ),
  );
}

class _Finish extends StatelessWidget {
  const _Finish({
    required this.state,
    required this.katas,
    required this.track,
  });

  final SprintState state;
  final List<Kata> katas;
  final String track;

  @override
  Widget build(BuildContext context) {
    final sprints = context.watchDojo().sprints;
    final best = sprints
        .where((s) => s.track == track)
        .fold(0, (b, s) => s.correct > b ? s.correct : b);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('${state.correct}', style: context.text.displayLarge),
            Text('right out of ${state.total}', style: context.text.titleLarge),
            const SizedBox(height: 10),
            Text(
              state.correct > 0 && state.correct >= best
                  ? 'Your best $track sprint'
                  : 'Your best $track sprint is $best',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => SprintPage(katas: katas, track: track),
                ),
              ),
              child: const Text('Again'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
