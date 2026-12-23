import 'package:tablevine/core/core.dart';

import '../../domain/guest.dart';

/// Creates a guest, or edits [existing].
class GuestFormPage extends StatefulWidget {
  const GuestFormPage({super.key, this.existing});

  final Guest? existing;

  @override
  State<GuestFormPage> createState() => _GuestFormPageState();
}

class _GuestFormPageState extends State<GuestFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _note = TextEditingController(text: widget.existing?.note);
  late final Set<String> _needs = {...?widget.existing?.needs};

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Guest>>();
    final guest = Guest(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      needs: dietaryNeeds.where(_needs.contains).toList(),
      note: _note.text.trim(),
    );
    context.pop<void>();
    await (widget.existing == null ? cubit.add(guest) : cubit.update(guest));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'New guest' : 'Edit guest'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextFormField(
            controller: _name,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SectionHeader('What should the kitchen know?'),
          NeedChips(
            selected: _needs,
            onToggle: (need) => setState(
              () => _needs.contains(need)
                  ? _needs.remove(need)
                  : _needs.add(need),
            ),
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Remember',
              hintText: 'Loves oysters, always late',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.md),
          FilledButton(onPressed: _save, child: const Text('Save guest')),
        ],
      ),
    ),
  );
}

/// Multi-select chips for dietary needs.
class NeedChips extends StatelessWidget {
  const NeedChips({super.key, required this.selected, required this.onToggle});

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final need in dietaryNeeds)
        FilterChip(
          label: Text(
            need,
            style: TextStyle(
              color: selected.contains(need)
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: selected.contains(need),
          onSelected: (_) => onToggle(need),
        ),
    ],
  );
}
