import 'package:flutter/services.dart';
import 'package:pulsefit/core/core.dart';

import '../../domain/session_draft.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/session_cubit.dart';
import '../widgets/logged_sets.dart';
import '../widgets/rest_timer.dart';
import '../widgets/set_logger.dart';
import 'exercise_page.dart';
import 'summary_page.dart';

class SessionPage extends StatelessWidget {
  const SessionPage({super.key, required this.program, this.draft});

  final Program program;
  final SessionDraft? draft;

  @override
  Widget build(BuildContext context) => BlocProvider<SessionCubit>(
    create: (context) => SessionCubit(
      program,
      draft: draft,
      autoRest: context.read<PrefsCubit>().state.autoRest,
      onChanged: context.read<DraftCubit>().save,
    ),
    child: const _SessionView(),
  );
}

class _SessionView extends StatelessWidget {
  const _SessionView();

  Future<void> _finish(BuildContext context) async {
    final session = context.read<SessionCubit>();
    if (session.completedSets == 0) {
      context.toast('Log at least one working set first');
      return;
    }
    if (!session.isComplete &&
        !await context.confirm(
          title: 'Finish early?',
          message:
              '${session.completedSets} of ${session.targetSets} sets are done. They will be saved.',
          action: 'Finish',
        )) {
      return;
    }
    if (!context.mounted) return;
    final log = session.finish();
    context.read<CollectionCubit<WorkoutLog>>().add(log);
    context.read<DraftCubit>().clear();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => SummaryPage(logId: log.id)),
    );
  }

  Future<void> _leave(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave workout?'),
        content: const Text('Keep your sets to resume later, or discard them.'),
        actions: [
          TextButton(
            onPressed: () => context.pop(true),
            child: const Text('Discard'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
            onPressed: () => context.pop(false),
            child: const Text('Keep for later'),
          ),
        ],
      ),
    );
    if (leave == null || !context.mounted) return;
    if (leave) context.read<DraftCubit>().clear();
    context.pop<void>();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<SessionCubit, SessionState>(
    listenWhen: (before, after) => before.rest > 0 && after.rest == 0,
    listener: (_, _) => HapticFeedback.mediumImpact(),
    builder: (context, state) {
      final cubit = context.read<SessionCubit>();
      final exercise = cubit.exercise;
      return PopScope(
        canPop: state.sets.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave(context);
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(Fmt.clock(Duration(seconds: state.elapsed))),
            actions: [
              IconButton(
                tooltip: state.paused ? 'Resume' : 'Pause',
                onPressed: cubit.togglePause,
                icon: Icon(
                  state.paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                ),
              ),
              TextButton(
                onPressed: () => _finish(context),
                child: const Text('Finish'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: cubit.completedSets / cubit.targetSets,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: Gap.md),
                  Text(
                    '${cubit.completedSets}/${cubit.targetSets}',
                    style: context.text.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.muscle,
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                        Text(exercise.name, style: context.text.headlineMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Technique and history',
                    onPressed: () =>
                        context.push<void>(ExercisePage(name: exercise.name)),
                    icon: const Icon(Icons.info_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              if (cubit.isComplete)
                _AllDone(onSave: () => _finish(context))
              else if (state.rest > 0)
                RestTimer(seconds: state.rest, total: state.restTotal)
              else
                SetLogger(
                  key: ValueKey('${exercise.name}-${state.sets.length}'),
                  exercise: exercise,
                ),
              const LoggedSets(),
              const SectionHeader('Workout plan'),
              for (final (i, e) in cubit.program.exercises.indexed)
                ListTile(
                  selected: i == state.exerciseIndex,
                  onTap: () => cubit.select(i),
                  leading: Icon(
                    state.completed(e.name) >= cubit.target(e)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                  ),
                  title: Text(e.name),
                  trailing: Text(
                    '${state.completed(e.name)}/${cubit.target(e)}',
                    style: context.text.titleSmall,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _AllDone extends StatelessWidget {
  const _AllDone({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.emoji_events_rounded,
          size: 56,
          color: context.colors.tertiary,
        ),
        const SizedBox(height: Gap.sm),
        Text(
          'All sets done',
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(onPressed: onSave, child: const Text('Save workout')),
        const SizedBox(height: Gap.sm),
        OutlinedButton(
          onPressed: context.read<SessionCubit>().addSet,
          child: const Text('Add another set'),
        ),
      ],
    ),
  );
}
