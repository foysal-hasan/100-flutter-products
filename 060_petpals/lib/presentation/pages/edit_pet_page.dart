import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';
import '../cubits/settings_cubit.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';

const _coats = [
  Color(0xFFE08E45), Color(0xFFB7793F), Color(0xFF7C5A3A), Color(0xFF52525B), //
  Color(0xFF9CA3AF), Color(0xFFD9A441), Color(0xFFD6C3A5),
];

/// Adds a family pet or changes one.
class EditPetPage extends StatefulWidget {
  const EditPetPage({super.key, this.editing});

  final Pet? editing;

  @override
  State<EditPetPage> createState() => _EditPetPageState();
}

class _EditPetPageState extends State<EditPetPage> {
  final _form = GlobalKey<FormState>();
  late final WeightUnit _unit = context.read<SettingsCubit>().state.unit;
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _breed = TextEditingController(text: widget.editing?.breed);
  late final _chip = TextEditingController(text: widget.editing?.chip);
  late final _allergies = TextEditingController(
    text: widget.editing?.allergies,
  );
  late final _vet = TextEditingController(text: widget.editing?.vet);
  late final _target = TextEditingController(
    text: widget.editing?.targetWeight == null
        ? null
        : (widget.editing!.targetWeight! * _unit.perKilo).toStringAsFixed(1),
  );
  late Species _species = widget.editing?.species ?? Species.dog;
  late PetSize _size = widget.editing?.size ?? PetSize.medium;
  late Color _color = widget.editing?.color ?? _coats.first;
  late DateTime _born = widget.editing?.born ?? _yearAgo();

  static DateTime _yearAgo() {
    final now = DateTime.now();
    return DateTime(now.year - 1, now.month, now.day);
  }

  @override
  void dispose() {
    for (final c in [_name, _breed, _chip, _allergies, _vet, _target]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _born,
      firstDate: DateTime(1995),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _born = picked);
  }

  Pet _result() {
    final target = double.tryParse(_target.text.trim());
    final base =
        widget.editing ??
        Pet(
          id: newId(),
          name: '',
          species: _species,
          breed: '',
          born: _born,
          size: _size,
          about: '',
          color: _color,
          owned: true,
          since: DateTime.now(),
        );
    return base.copyWith(
      name: _name.text.trim(),
      breed: _breed.text.trim(),
      species: _species,
      size: _size,
      born: _born,
      color: _color,
      chip: _chip.text.trim(),
      allergies: _allergies.text.trim(),
      vet: _vet.text.trim(),
      targetWeight: () => target == null ? null : target / _unit.perKilo,
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Pet>>();
    final pet = _result();
    widget.editing == null ? cubit.add(pet) : cubit.update(pet);
    context
      ..pop<void>()
      ..toast(widget.editing == null ? '${pet.name} joined' : 'Changes saved');
  }

  Future<void> _remove() async {
    final pet = widget.editing!;
    final cubit = context.read<CollectionCubit<Pet>>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await context.confirm(
      title: 'Remove ${pet.name}?',
      message: 'Reminders and records are hidden with it.',
      action: 'Remove',
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    cubit.remove(pet.id);
    showUndo(messenger, '${pet.name} removed', () => cubit.add(pet));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.editing == null ? 'Add a pet' : 'Edit pet'),
      actions: [
        if (widget.editing != null)
          IconButton(
            tooltip: 'Remove pet',
            onPressed: _remove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Center(
            child: SizedBox(
              width: 168,
              height: 150,
              child: PetFace(
                species: _species,
                color: _color,
                label: 'Preview',
                hasCollar: true,
                radius: 34,
                seed: 1,
              ),
            ),
          ),
          const SizedBox(height: Gap.md),
          _CoatRow(
            selected: _color,
            onSelected: (c) => setState(() => _color = c),
          ),
          const SizedBox(height: Gap.lg),
          Center(
            child: ChoiceChips<Species>(
              values: Species.values,
              selected: _species,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _species = s),
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: Validators.required,
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _breed,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Breed or mix'),
            validator: Validators.required,
          ),
          const SizedBox(height: Gap.md),
          OutlinedButton.icon(
            onPressed: _pickBirthday,
            icon: const Icon(Icons.cake_rounded),
            label: Text('Born ${Fmt.date(_born)}'),
          ),
          const SizedBox(height: Gap.md),
          SegmentedButton<PetSize>(
            showSelectedIcon: false,
            segments: [
              for (final s in PetSize.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_size},
            onSelectionChanged: (s) => setState(() => _size = s.first),
          ),
          const SectionHeader('Good to know'),
          TextFormField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Healthy weight (optional)',
              suffixText: _unit.label,
            ),
            validator: (v) => (v ?? '').trim().isEmpty
                ? null
                : Validators.number(min: 0.1, max: 250)(v),
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _chip,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Microchip number (optional)',
            ),
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _allergies,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Allergies (optional)',
            ),
          ),
          const SizedBox(height: Gap.md),
          TextFormField(
            controller: _vet,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Vet and phone (optional)',
            ),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    ),
  );
}

class _CoatRow extends StatelessWidget {
  const _CoatRow({required this.selected, required this.onSelected});

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 10,
    children: [
      for (final (i, color) in _coats.indexed)
        Semantics(
          button: true,
          selected: color == selected,
          label: 'Coat ${i + 1}',
          child: GestureDetector(
            onTap: () => onSelected(color),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: color,
              child: color == selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
    ],
  );
}
