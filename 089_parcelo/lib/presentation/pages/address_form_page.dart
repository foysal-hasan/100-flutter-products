import 'package:parcelo/core/core.dart';

import '../../domain/address.dart';
import '../../domain/town.dart';
import '../widgets/common.dart';

/// Adds an address, or edits [address] when given.
class AddressFormPage extends StatefulWidget {
  const AddressFormPage({super.key, this.address});

  final Address? address;

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.address?.name);
  late final _street = TextEditingController(text: widget.address?.street);
  late final _postcode = TextEditingController(text: widget.address?.postcode);
  late final _phone = TextEditingController(text: widget.address?.phone);
  late String _town = widget.address?.town ?? towns.first.name;
  late bool _isHome = widget.address?.isHome ?? false;

  @override
  void dispose() {
    for (final c in [_name, _street, _postcode, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Address>>();
    final address = Address(
      id: widget.address?.id ?? newId(),
      name: _name.text.trim(),
      street: _street.text.trim(),
      town: _town,
      postcode: _postcode.text.trim().toUpperCase(),
      phone: _phone.text.trim(),
      isHome: _isHome,
    );
    final formerHome = cubit.items
        .where((a) => a.isHome && a.id != address.id)
        .firstOrNull;
    widget.address == null ? cubit.add(address) : cubit.update(address);
    if (_isHome && formerHome != null) cubit.update(formerHome.asHome(false));
    context
      ..pop<void>()
      ..toast('Address saved');
  }

  @override
  Widget build(BuildContext context) {
    final address = widget.address;
    return Scaffold(
      appBar: AppBar(
        title: Text(address == null ? 'New address' : 'Edit address'),
        actions: [
          if (address != null && !address.isHome)
            IconButton(
              tooltip: 'Delete address',
              onPressed: () => context
                ..removeWithUndo<Address>(address, '${address.name} deleted')
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _name,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name or company'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _street,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Street and number'),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _postcode,
                    validator: Validators.required,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Postcode'),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: _town,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Town'),
                    items: [
                      for (final town in towns)
                        DropdownMenuItem(
                          value: town.name,
                          child: Text(
                            town.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (town) => setState(() => _town = town!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone',
                helperText: 'Optional, for the driver',
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('This is my home address'),
              subtitle: const Text('Used as sender and for new parcels'),
              value: _isHome,
              onChanged: address?.isHome ?? false
                  ? null
                  : (value) => setState(() => _isHome = value),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: FilledButton(
          onPressed: _save,
          child: const Text('Save address'),
        ),
      ),
    );
  }
}
