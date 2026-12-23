import 'package:pulsefit/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/workout.dart';
import '../widgets/movement_list.dart';
import '../widgets/program_card.dart';
import 'exercise_form_page.dart';
import 'program_editor_page.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  bool _exercises = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Library'),
      actions: [
        IconButton(
          tooltip: _exercises ? 'New exercise' : 'New program',
          onPressed: () => context.push<void>(
            _exercises ? const ExerciseFormPage() : const ProgramEditorPage(),
          ),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Programs')),
                ButtonSegment(value: true, label: Text('Exercises')),
              ],
              selected: {_exercises},
              onSelectionChanged: (value) =>
                  setState(() => _exercises = value.first),
            ),
          ),
        ),
        Expanded(
          child: _exercises
              ? CollectionView<Movement>(
                  builder: (context, movements) =>
                      MovementList(movements: movements),
                )
              : const _Programs(),
        ),
      ],
    ),
  );
}

class _Programs extends StatefulWidget {
  const _Programs();

  @override
  State<_Programs> createState() => _ProgramsState();
}

class _ProgramsState extends State<_Programs> {
  static const _yours = 'Yours';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) => CollectionView<Program>(
    builder: (context, programs) {
      final visible = [
        for (final p in programs)
          if (_filter == 'All' ||
              p.focus == _filter ||
              (_filter == _yours && p.custom))
            p,
      ];
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          ChoiceChips<String>(
            values: const ['All', _yours, ...Program.focuses],
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
          ),
          if (visible.isEmpty)
            EmptyState(
              icon: Icons.edit_note_rounded,
              title: _filter == _yours
                  ? 'Build your own program'
                  : 'Nothing here yet',
              message: 'Pick exercises, sets and rest. Start in two minutes.',
              actionLabel: 'New program',
              onAction: () => context.push<void>(const ProgramEditorPage()),
            ),
          for (final program in visible)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: ProgramCard(program),
            ),
        ],
      );
    },
  );
}
