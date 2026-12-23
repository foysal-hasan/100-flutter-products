import 'package:pulsefit/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/units.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../training_context.dart';
import '../widgets/movement_list.dart';
import '../widgets/muscle_style.dart';
import '../widgets/prescription_sheet.dart';

/// Creates a program, or edits one the user owns.
class ProgramEditorPage extends StatefulWidget {
  const ProgramEditorPage({super.key, this.program});

  final Program? program;

  @override
  State<ProgramEditorPage> createState() => _ProgramEditorPageState();
}

class _ProgramEditorPageState extends State<ProgramEditorPage> {
  static const _palette = [
    0xFFE5383B,
    0xFF7048E8,
    0xFFE8590C,
    0xFF1098AD,
    0xFF2B8A3E,
    0xFF1C7ED6,
  ];

  late final _title = TextEditingController(text: widget.program?.title);
  late final _summary = TextEditingController(text: widget.program?.summary);
  late String _level = widget.program?.level ?? Program.levels.first;
  late String _focus = widget.program?.focus ?? Program.focuses.first;
  late int _color = widget.program?.color ?? _palette.first;
  late List<Exercise> _exercises = [...?widget.program?.exercises];

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final movement = await context.push<Movement>(
      _PickExercisePage(taken: {for (final e in _exercises) e.name}),
    );
    if (movement == null || !mounted) return;
    final rest = context.read<PrefsCubit>().state.restSeconds;
    setState(
      () => _exercises = [..._exercises, movement.prescribe(restSeconds: rest)],
    );
  }

  Future<void> _edit(int index) async {
    final edited = await context.sheet<Exercise>(
      (_) => PrescriptionSheet(exercise: _exercises[index]),
    );
    if (edited == null || !mounted) return;
    setState(() => _exercises = [..._exercises]..[index] = edited);
  }

  void _save() {
    final problem = Program.problem(_title.text, _exercises);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    final programs = context.read<CollectionCubit<Program>>();
    final program = Program(
      id: widget.program?.id ?? newId(),
      title: _title.text.trim(),
      level: _level,
      focus: _focus,
      color: _color,
      exercises: _exercises,
      summary: _summary.text.trim(),
      custom: true,
    );
    widget.program == null ? programs.add(program) : programs.update(program);
    context
      ..pop<void>()
      ..toast('${program.title} saved');
  }

  @override
  Widget build(BuildContext context) => _scaffold(context, context.unit);

  Widget _scaffold(BuildContext context, WeightUnit unit) => Scaffold(
    appBar: AppBar(
      title: Text(widget.program == null ? 'New program' : 'Edit program'),
    ),
    body: ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      buildDefaultDragHandles: false,
      onReorderItem: (from, to) => setState(() {
        final list = [..._exercises];
        list.insert(to, list.removeAt(from));
        _exercises = list;
      }),
      header: _header(context),
      footer: Padding(
        padding: const EdgeInsets.only(top: Gap.md),
        child: OutlinedButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add exercise'),
        ),
      ),
      itemCount: _exercises.length,
      itemBuilder: (context, index) {
        final e = _exercises[index];
        return ListTile(
          key: ValueKey(e.name),
          contentPadding: EdgeInsets.zero,
          onTap: () => _edit(index),
          leading: MuscleBadge(e.muscle, size: 42),
          title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${e.sets} × ${e.reps} · ${unit.load(e.weight)} · ${e.restSeconds}s',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Remove ${e.name}',
                onPressed: () => setState(
                  () => _exercises = [..._exercises]..removeAt(index),
                ),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
              ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle_rounded),
              ),
            ],
          ),
        );
      },
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save program')),
    ),
  );

  Widget _header(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _title,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Program name'),
      ),
      const SizedBox(height: Gap.md),
      TextField(
        controller: _summary,
        textCapitalization: TextCapitalization.sentences,
        maxLines: 2,
        minLines: 1,
        decoration: const InputDecoration(labelText: 'What is it for?'),
      ),
      const SizedBox(height: Gap.lg),
      ChoiceChips<String>(
        values: Program.focuses,
        selected: _focus,
        onSelected: (value) => setState(() => _focus = value),
      ),
      const SizedBox(height: Gap.sm),
      ChoiceChips<String>(
        values: Program.levels,
        selected: _level,
        onSelected: (value) => setState(() => _level = value),
      ),
      const SizedBox(height: Gap.lg),
      Row(
        spacing: Gap.md,
        children: [
          for (final color in _palette)
            Semantics(
              button: true,
              label: 'Colour ${_palette.indexOf(color) + 1}',
              child: GestureDetector(
                onTap: () => setState(() => _color = color),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(color),
                    shape: BoxShape.circle,
                  ),
                  child: color == _color
                      ? const Icon(Icons.check_rounded, color: Colors.white)
                      : null,
                ),
              ),
            ),
        ],
      ),
      const SectionHeader('Exercises'),
      if (_exercises.isEmpty)
        Text(
          'Add the movements in the order you want to train them.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
    ],
  );
}

class _PickExercisePage extends StatelessWidget {
  const _PickExercisePage({required this.taken});

  final Set<String> taken;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add exercise')),
    body: CollectionView<Movement>(
      builder: (context, movements) => MovementList(
        movements: movements,
        disabled: taken,
        onPicked: context.pop,
      ),
    ),
  );
}
