import 'package:gadgetry/core/core.dart';

import '../../domain/address.dart';

/// Creates an address, or edits [existing].
class AddressFormPage extends StatefulWidget {
  const AddressFormPage({super.key, this.existing});

  final Address? existing;

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _form = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.existing?.label);
  late final _recipient = TextEditingController(
    text:
        widget.existing?.recipient ??
        context.read<AccountCubit>().state.user?.name,
  );
  late final _street = TextEditingController(text: widget.existing?.street);
  late final _city = TextEditingController(text: widget.existing?.city);
  late final _postcode = TextEditingController(text: widget.existing?.postcode);
  late bool _isDefault = widget.existing?.isDefault ?? false;

  @override
  void dispose() {
    for (final field in [_label, _recipient, _street, _city, _postcode]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final book = context.read<CollectionCubit<Address>>();
    final others = book.items.where((a) => a.id != widget.existing?.id);
    final address = Address(
      id: widget.existing?.id ?? newId(),
      label: _label.text.trim(),
      recipient: _recipient.text.trim(),
      street: _street.text.trim(),
      city: _city.text.trim(),
      postcode: _postcode.text.trim().toUpperCase(),
      isDefault: _isDefault || others.isEmpty,
    );
    final isSaved = widget.existing == null
        ? await book.add(address)
        : await book.update(address);
    if (!isSaved) return;
    if (address.isDefault) {
      for (final other in others.where((a) => a.isDefault).toList()) {
        await book.update(other.copyWith(isDefault: false));
      }
    }
    if (mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'New address' : 'Edit address'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (final (name, controller, label, hint, validator) in [
            ('label', _label, 'Name of this place', 'Home', null),
            ('recipient', _recipient, 'Recipient', null, null),
            ('street', _street, 'Street and number', null, null),
            ('city', _city, 'City', null, null),
            ('postcode', _postcode, 'Postcode', null, validatePostcode),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: TextFormField(
                key: ValueKey(name),
                controller: controller,
                validator: validator ?? Validators.required,
                textInputAction: TextInputAction.next,
                textCapitalization: name == 'postcode'
                    ? TextCapitalization.characters
                    : TextCapitalization.words,
                decoration: InputDecoration(labelText: label, hintText: hint),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Use by default'),
            value: _isDefault,
            onChanged: (value) => setState(() => _isDefault = value),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save address')),
    ),
  );
}
