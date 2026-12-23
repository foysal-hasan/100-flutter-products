import 'package:plantora/core/core.dart';

import '../../domain/garden.dart';

/// Adds a journal note, or edits [existing].
class JournalFormPage extends StatefulWidget {
  const JournalFormPage({
    super.key,
    required this.plant,
    this.existing,
    this.last,
  });

  final GardenPlant plant;
  final JournalEntry? existing;

  /// Latest entry, used as the starting height.
  final JournalEntry? last;

  @override
  State<JournalFormPage> createState() => _JournalFormPageState();
}

class _JournalFormPageState extends State<JournalFormPage> {
  final _form = GlobalKey<FormState>();
  late final _height = TextEditingController(
    text: switch (widget.existing ?? widget.last) {
      null => '',
      final entry => entry.heightCm.toStringAsFixed(0),
    },
  );
  late final _note = TextEditingController(text: widget.existing?.note);
  late int _health = widget.existing?.health ?? 4;

  @override
  void dispose() {
    _height.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final entry = JournalEntry(
      id: widget.existing?.id ?? newId(),
      plantId: widget.plant.id,
      at: widget.existing?.at ?? DateTime.now(),
      heightCm: double.parse(_height.text.trim()),
      health: _health,
      note: _note.text.trim(),
    );
    final journal = context.read<CollectionCubit<JournalEntry>>();
    final isSaved = widget.existing == null
        ? await journal.add(entry)
        : await journal.update(entry);
    if (mounted && isSaved) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.existing == null
            ? 'How is ${widget.plant.nickname}?'
            : 'Edit note',
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            JournalEntry.healthLabels[_health - 1],
            style: context.text.headlineSmall,
          ),
          Slider(
            value: _health.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: JournalEntry.healthLabels[_health - 1],
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
            onChanged: (value) => setState(() => _health = value.round()),
          ),
          const SizedBox(height: Gap.sm),
          TextFormField(
            key: const ValueKey('height'),
            controller: _height,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.number(min: 1, max: 600),
            decoration: const InputDecoration(
              labelText: 'Height',
              suffixText: 'cm',
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const ValueKey('note'),
            controller: _note,
            minLines: 4,
            maxLines: 8,
            maxLength: 300,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'New leaves, flowers, anything odd',
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save note')),
    ),
  );
}
