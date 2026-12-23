import 'package:plantora/core/core.dart';

import '../../domain/space.dart';

/// Sheet that creates a space, or edits [existing].
class SpaceForm extends StatefulWidget {
  const SpaceForm({super.key, this.existing});

  final Space? existing;

  @override
  State<SpaceForm> createState() => _SpaceFormState();
}

class _SpaceFormState extends State<SpaceForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late int _light = widget.existing?.light ?? 2;
  late int _humidity = widget.existing?.humidity ?? 2;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final spaces = context.read<CollectionCubit<Space>>();
    final space = Space(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      light: _light,
      humidity: _humidity,
    );
    final isSaved = widget.existing == null
        ? await spaces.add(space)
        : await spaces.update(space);
    if (mounted && isSaved) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.existing == null ? 'New space' : 'Edit space',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Kitchen window',
          ),
        ),
        for (final (title, labels, value, onChanged) in [
          (
            'Light at noon',
            Space.lightLabels,
            _light,
            (int v) => setState(() => _light = v),
          ),
          (
            'Air',
            Space.humidityLabels,
            _humidity,
            (int v) => setState(() => _humidity = v),
          ),
        ]) ...[
          const SizedBox(height: Gap.lg),
          Text(title, style: context.text.titleSmall),
          const SizedBox(height: Gap.sm),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final MapEntry(key: level, value: label) in labels.entries)
                ButtonSegment(
                  value: level,
                  label: FittedBox(child: Text(label)),
                ),
            ],
            selected: {value},
            onSelectionChanged: (values) => onChanged(values.first),
          ),
        ],
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save space')),
      ],
    ),
  );
}
