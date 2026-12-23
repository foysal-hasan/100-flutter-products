import 'package:mathsprint/core/core.dart';

import '../../domain/player.dart';
import '../../domain/run.dart';
import '../cubits/run_recorder.dart';
import '../train_context.dart';
import '../widgets/run_details.dart';
import '../widgets/style.dart';

/// Summary of a run with every problem. Also opened from history.
class ResultPage extends StatelessWidget {
  const ResultPage({super.key, required this.runId, this.outcome});

  final String runId;

  /// Set right after the run.
  final RunOutcome? outcome;

  void _delete(BuildContext context, Run run) {
    final runs = context.read<CollectionCubit<Run>>()..remove(run.id);
    showUndo(context, 'Run deleted', () => runs.add(run));
    context.pop<void>();
  }

  void _again(BuildContext context, Run run) {
    Navigator.of(context).pop();
    context.startSkill(run.skill!, run.kind, level: run.level);
  }

  @override
  Widget build(BuildContext context) {
    final run = context.watch<CollectionCubit<Run>>().byId(runId);
    if (run == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.flag_rounded,
          title: 'This run was deleted',
        ),
      );
    }
    final missed = {
      for (final a in run.answers)
        if (!a.isCorrect) a.problem,
    }.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(outcome == null ? Fmt.weekday(run.at) : 'Finished'),
        actions: [
          if (outcome == null)
            IconButton(
              tooltip: 'Delete run',
              onPressed: () => _delete(context, run),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Headline(run: run, outcome: outcome),
          if (outcome?.levelChange case final change? when change != 0) ...[
            const SizedBox(height: 14),
            _LevelNote(run: run, isUp: change > 0, level: outcome!.levelAfter!),
          ],
          const SizedBox(height: 18),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Right',
                  value: '${run.correct}/${run.answers.length}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Per answer',
                  value: secondsLabel(run.secondsPerAnswer),
                ),
              ),
              Expanded(
                child: StatTile(label: 'In a row', value: '${run.bestStreak}'),
              ),
            ],
          ),
          if (run.answers.length > 2) ...[
            const SectionHeader('Time per answer'),
            AppCard(child: RunPace(run: run)),
          ],
          SectionHeader(
            'Answers',
            actionLabel: missed.isEmpty ? null : 'Practise missed',
            onAction: () => context.startProblems('Missed problems', missed),
          ),
          AnswerList(answers: run.answers),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Row(
          spacing: 10,
          children: [
            if (run.skill != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _again(context, run),
                  child: const Text('Run again'),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop<void>(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.run, required this.outcome});

  final Run run;
  final RunOutcome? outcome;

  String get _comparison {
    final best = outcome?.previousBest;
    if (outcome == null) return '${run.kind.label} at ${Fmt.time(run.at)}';
    if (!run.kind.isRanked) {
      return '${run.answers.length} answers in ${raceTime(run.ms)}';
    }
    if (best == null) return 'First result at this level';
    return outcome!.isBest
        ? 'New record, before it was ${runFigure(best)}'
        : 'Your record is ${runFigure(best)}';
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              run.skill == null
                  ? run.title
                  : '${run.title}, level ${run.level}',
              style: context.text.titleMedium,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                runFigure(run),
                style: context.text.displayLarge?.copyWith(
                  fontSize: 92,
                  height: 1.1,
                  letterSpacing: -4,
                  color: context.colors.primary,
                ),
              ),
            ),
            Text(
              _comparison,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      if (outcome?.isBest ?? false)
        const Icon(
          Icons.emoji_events_rounded,
          size: 96,
          color: Color(0xFFE9A21B),
          semanticLabel: 'New record',
        )
      else
        SkillBadge(run.skill, size: 84),
    ],
  );
}

class _LevelNote extends StatelessWidget {
  const _LevelNote({
    required this.run,
    required this.isUp,
    required this.level,
  });

  final Run run;
  final bool isUp;
  final int level;

  @override
  Widget build(BuildContext context) => AppCard(
    color: isUp
        ? Color.alphaBlend(
            goodGreen.withValues(alpha: 0.14),
            context.colors.surfaceContainerLow,
          )
        : null,
    child: Row(
      spacing: 14,
      children: [
        Icon(
          isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
          size: 34,
          color: isUp ? goodGreen : context.colors.tertiary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUp ? 'Up to level $level' : 'Back to level $level',
                style: context.text.titleMedium,
              ),
              Text(
                isUp
                    ? 'Next target: ${secondsLabel(targetSeconds(level))} per '
                          'answer with 90% right.'
                    : 'A few accurate runs bring you back quickly.',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
