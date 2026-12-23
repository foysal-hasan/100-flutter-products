import 'package:pulsefit/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import '../widgets/effort_picker.dart';
import 'exercise_page.dart';
import 'program_page.dart';

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({super.key, required this.logId});

  final String logId;

  void _delete(BuildContext context, WorkoutLog log) {
    final logs = context.read<CollectionCubit<WorkoutLog>>();
    context.pop<void>();
    logs.remove(log.id);
    context.undoToast('Workout deleted', () => logs.add(log));
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watchLogs();
    final log = logs.where((l) => l.id == logId).firstOrNull;
    if (log == null) return Scaffold(appBar: AppBar());
    final unit = context.unit;
    final records = {for (final r in recordsIn(log, logs)) r.exercise: r};
    final program = log.programId == null
        ? null
        : context.watch<CollectionCubit<Program>>().byId(log.programId!);
    return Scaffold(
      appBar: AppBar(
        title: Text(log.title),
        actions: [
          IconButton(
            tooltip: 'Edit notes',
            onPressed: () => context.sheet<void>((_) => _NotesSheet(log: log)),
            icon: const Icon(Icons.edit_note_rounded),
          ),
          IconButton(
            tooltip: 'Delete workout',
            onPressed: () => _delete(context, log),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            '${Fmt.pattern('EEEE d MMMM', log.date)} at ${Fmt.time(log.date)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'Time', value: '${log.minutes} min'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Volume',
                  value: unit.volume(log.volume),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Effort',
                  value: log.effort == 0 ? '-' : effortLabels[log.effort - 1],
                ),
              ),
            ],
          ),
          if (log.notes.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    color: context.colors.primary,
                  ),
                  Expanded(
                    child: Text(log.notes, style: context.text.bodyLarge),
                  ),
                ],
              ),
            ),
          ],
          for (final name in log.exerciseNames)
            _ExerciseBlock(
              name: name,
              sets: log.sets.where((s) => s.exercise == name).toList(),
              isRecord: records.containsKey(name),
            ),
        ],
      ),
      bottomNavigationBar: program == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton.icon(
                onPressed: () =>
                    context.push<void>(ProgramPage(programId: program.id)),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Do it again'),
              ),
            ),
    );
  }
}

class _ExerciseBlock extends StatelessWidget {
  const _ExerciseBlock({
    required this.name,
    required this.sets,
    required this.isRecord,
  });

  final String name;
  final List<SetLog> sets;
  final bool isRecord;

  @override
  Widget build(BuildContext context) {
    var number = 0;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.md),
      child: AppCard(
        onTap: () => context.push<void>(ExercisePage(name: name)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: context.text.titleMedium)),
                if (isRecord)
                  Pill(
                    'Record',
                    icon: Icons.workspace_premium_rounded,
                    color: context.colors.tertiary,
                  ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            for (final set in sets)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        set.warmUp ? 'Warm-up' : 'Set ${++number}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      '${context.unit.load(set.weight)} × ${set.reps}',
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotesSheet extends StatefulWidget {
  const _NotesSheet({required this.log});

  final WorkoutLog log;

  @override
  State<_NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<_NotesSheet> {
  late final _notes = TextEditingController(text: widget.log.notes);
  late int _effort = widget.log.effort;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Effort and notes', style: context.text.titleLarge),
      const SizedBox(height: Gap.lg),
      EffortPicker(
        value: _effort,
        onChanged: (value) => setState(() => _effort = value),
      ),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _notes,
        minLines: 3,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'How did it feel?'),
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(
        onPressed: () {
          context.read<CollectionCubit<WorkoutLog>>().update(
            widget.log.copyWith(notes: _notes.text.trim(), effort: _effort),
          );
          context.pop<void>();
        },
        child: const Text('Save'),
      ),
    ],
  );
}
