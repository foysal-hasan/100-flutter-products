import 'package:pulsefit/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/plan.dart';
import '../../domain/session_draft.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../training_context.dart';
import '../widgets/body_map.dart';
import '../widgets/muscle_style.dart';
import '../widgets/workout_tile.dart';
import 'exercise_page.dart';
import 'program_editor_page.dart';
import 'session_page.dart';

class ProgramPage extends StatelessWidget {
  const ProgramPage({super.key, required this.programId});

  final String programId;

  Future<void> _start(BuildContext context, Program program) async {
    final drafts = context.read<DraftCubit>();
    SessionDraft? resume;
    if (drafts.state != null) {
      if (drafts.state!.program.id == program.id) {
        resume = drafts.state;
      } else if (await context.confirm(
        title: 'Replace unfinished workout?',
        message:
            '${drafts.state!.program.title} has ${drafts.state!.sets.length} '
            'unsaved sets. Starting this one discards them.',
        action: 'Start new',
      )) {
        drafts.clear();
      } else {
        return;
      }
    }
    if (!context.mounted) return;
    context.push<void>(SessionPage(program: program, draft: resume));
  }

  Future<void> _duplicate(BuildContext context, Program program) async {
    final copy = program.duplicate(newId());
    context.read<CollectionCubit<Program>>().add(copy);
    await context.push<void>(ProgramEditorPage(program: copy));
  }

  void _delete(BuildContext context, Program program) {
    final programs = context.read<CollectionCubit<Program>>();
    final plan = context.read<CollectionCubit<PlanDay>>();
    final days = plan.items.where((d) => d.programId == program.id).toList();
    context.pop();
    programs.remove(program.id);
    for (final day in days) {
      plan.remove(day.id);
    }
    context.undoToast('${program.title} deleted', () {
      programs.add(program);
      days.forEach(plan.add);
    });
  }

  @override
  Widget build(BuildContext context) {
    final program = context.select(
      (CollectionCubit<Program> c) => c.byId(programId),
    );
    if (program == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.fitness_center_rounded,
          title: 'This program was deleted',
        ),
      );
    }
    final logs = context.watchLogs();
    final past = logs.where((l) => l.programId == program.id).toList();
    final days = context
        .watch<CollectionCubit<PlanDay>>()
        .items
        .where((d) => d.programId == program.id)
        .map((d) => Fmt.pattern('EEEE', DateTime(2024, 1, d.weekday)))
        .join(', ');
    return Scaffold(
      appBar: AppBar(
        title: Text(program.title),
        actions: [
          IconButton(
            tooltip: program.custom ? 'Edit program' : 'Copy and customise',
            onPressed: () => program.custom
                ? context.push<void>(ProgramEditorPage(program: program))
                : _duplicate(context, program),
            icon: Icon(
              program.custom ? Icons.edit_outlined : Icons.copy_rounded,
            ),
          ),
          if (program.custom)
            IconButton(
              tooltip: 'Delete program',
              onPressed: () => _delete(context, program),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SizedBox(
            height: 190,
            child: ArtTile(
              color: Color(program.color),
              seed: program.id.hashCode,
              radius: 28,
              child: Center(
                child: BodyMap(
                  levels: {for (final e in program.exercises) e.muscle: 1},
                  color: Colors.white,
                  idle: Colors.white.withValues(alpha: 0.16),
                  height: 158,
                ),
              ),
            ),
          ),
          const SizedBox(height: Gap.lg),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              Pill(program.level, icon: Icons.signal_cellular_alt_rounded),
              Pill(
                '${program.estimatedMinutes} min',
                icon: Icons.schedule_rounded,
              ),
              Pill('${program.totalSets} sets', icon: Icons.repeat_rounded),
              if (days.isNotEmpty)
                Pill(
                  days,
                  icon: Icons.event_repeat_rounded,
                  color: context.colors.tertiary,
                ),
            ],
          ),
          if (program.summary.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            Text(program.summary, style: context.text.bodyLarge),
          ],
          const SectionHeader('Exercises'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                for (final (i, e) in program.exercises.indexed) ...[
                  if (i > 0) const Divider(),
                  _ExerciseRow(e, adviseLoad(e, logs)),
                ],
              ],
            ),
          ),
          if (past.isNotEmpty) ...[
            SectionHeader('Done ${past.length} times'),
            for (final log in past.take(3)) WorkoutTile(log),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => _start(context, program),
          child: Text(
            context.watch<DraftCubit>().state?.program.id == program.id
                ? 'Resume workout'
                : 'Start workout',
          ),
        ),
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow(this.exercise, this.advice);

  final Exercise exercise;
  final LoadAdvice advice;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: () => context.push<void>(ExercisePage(name: exercise.name)),
    leading: MuscleBadge(exercise.muscle, size: 42),
    title: Text(exercise.name),
    subtitle: Text('${exercise.muscle} · ${exercise.restSeconds}s rest'),
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${exercise.sets} × ${exercise.reps}',
          style: context.text.titleSmall,
        ),
        if (advice.weight > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (advice.change != 0)
                Icon(
                  advice.change > 0
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 13,
                  color: advice.change > 0
                      ? const Color(0xFF2FB673)
                      : context.colors.tertiary,
                ),
              Text(
                context.unit.format(advice.weight),
                style: context.text.bodySmall,
              ),
            ],
          ),
      ],
    ),
  );
}
