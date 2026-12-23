import 'package:pulsefit/core/core.dart';

import '../../domain/movement.dart';

class ExerciseFormPage extends StatefulWidget {
  const ExerciseFormPage({super.key, this.movement, this.used = false});

  final Movement? movement;

  /// A logged exercise keeps its name so that its history stays attached.
  final bool used;

  @override
  State<ExerciseFormPage> createState() => _ExerciseFormPageState();
}

class _ExerciseFormPageState extends State<ExerciseFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.movement?.name);
  late final _cues = TextEditingController(
    text: widget.movement?.cues.join('\n'),
  );
  late String _muscle = widget.movement?.muscle ?? muscles.first;
  late String _equipment = widget.movement?.equipment ?? equipmentTypes.first;

  @override
  void dispose() {
    _name.dispose();
    _cues.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final library = context.read<CollectionCubit<Movement>>();
    final movement = Movement(
      id: widget.movement?.id ?? newId(),
      name: _name.text.trim(),
      muscle: _muscle,
      equipment: _equipment,
      custom: true,
      cues: [
        for (final line in _cues.text.split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ],
    );
    widget.movement == null ? library.add(movement) : library.update(movement);
    context
      ..pop<void>()
      ..toast('${movement.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.movement == null ? 'New exercise' : 'Edit exercise'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextFormField(
            controller: _name,
            enabled: !widget.used,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) => movementNameProblem(
              value,
              context.read<CollectionCubit<Movement>>().items,
              id: widget.movement?.id,
            ),
            decoration: InputDecoration(
              labelText: 'Name',
              helperText: widget.used
                  ? 'Locked because you have logged it'
                  : null,
            ),
          ),
          const SectionHeader('Main muscle'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final muscle in muscles)
                _Choice(
                  label: muscle,
                  selected: muscle == _muscle,
                  onTap: () => setState(() => _muscle = muscle),
                ),
            ],
          ),
          const SectionHeader('Equipment'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final equipment in equipmentTypes)
                _Choice(
                  label: equipment,
                  selected: equipment == _equipment,
                  onTap: () => setState(() => _equipment = equipment),
                ),
            ],
          ),
          const SectionHeader('Technique cues'),
          TextField(
            controller: _cues,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'One cue per line'),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save exercise')),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(
      label,
      style: TextStyle(
        color: selected ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}
