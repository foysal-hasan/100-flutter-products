import 'package:forkful/core/core.dart';

import '../../domain/address.dart';
import '../widgets/checkout_pickers.dart';

/// Creates an address, or edits [existing].
class AddressFormPage extends StatefulWidget {
  const AddressFormPage({super.key, this.existing});

  final Address? existing;

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _form = GlobalKey<FormState>();
  late AddressKind _kind = widget.existing?.kind ?? AddressKind.home;
  late final _label = TextEditingController(text: widget.existing?.label);
  late final _street = TextEditingController(text: widget.existing?.street);
  late final _details = TextEditingController(text: widget.existing?.details);
  late final _instructions = TextEditingController(
    text: widget.existing?.instructions,
  );

  @override
  void dispose() {
    _label.dispose();
    _street.dispose();
    _details.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Address>>();
    final existing = widget.existing;
    final address = Address(
      id: existing?.id ?? newId(),
      kind: _kind,
      label: _label.text.trim(),
      street: _street.text.trim(),
      details: _details.text.trim(),
      instructions: _instructions.text.trim(),
      isDefault: existing?.isDefault ?? cubit.items.isEmpty,
    );
    context.pop<void>();
    await (existing == null ? cubit.add(address) : cubit.update(address));
  }

  static String? _streetRule(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    return RegExp(r'\d').hasMatch(text) ? null : 'Include the house number';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'New address' : 'Edit address'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            spacing: Gap.sm,
            children: [
              for (final kind in AddressKind.values)
                Expanded(
                  child: _KindTile(
                    kind: kind,
                    selected: kind == _kind,
                    onTap: () => setState(() => _kind = kind),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            controller: _label,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Home, office, gym',
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _street,
            validator: _streetRule,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Street and number'),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _details,
            decoration: const InputDecoration(
              labelText: 'Flat, floor or company',
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _instructions,
            minLines: 2,
            maxLines: 4,
            maxLength: 140,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Instructions for the rider',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.md),
          FilledButton(onPressed: _save, child: const Text('Save address')),
        ],
      ),
    ),
  );
}

class _KindTile extends StatelessWidget {
  const _KindTile({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final AddressKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = selected
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? tone.withValues(alpha: 0.1) : null,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: selected ? 1.6 : 1,
              color: selected ? tone : context.colors.outlineVariant,
            ),
          ),
          child: Column(
            spacing: 4,
            children: [
              Icon(addressIcon(kind), color: tone),
              Text(switch (kind) {
                AddressKind.home => 'Home',
                AddressKind.work => 'Work',
                AddressKind.other => 'Other',
              }, style: context.text.labelMedium?.copyWith(color: tone)),
            ],
          ),
        ),
      ),
    );
  }
}
