import 'package:invoicely/core/core.dart';

import '../books.dart';
import '../cubits/business_cubit.dart';
import '../widgets/kit.dart';

/// Edits what is printed at the top and bottom of documents.
class BusinessPage extends StatefulWidget {
  const BusinessPage({super.key});

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  late final Business _initial = context.readBusiness;
  late final _name = TextEditingController(text: _initial.name);
  late final _address = TextEditingController(text: _initial.address);
  late final _taxId = TextEditingController(text: _initial.taxId);
  late final _payTo = TextEditingController(text: _initial.payTo);
  late final _prefix = TextEditingController(text: _initial.prefix);

  @override
  void dispose() {
    for (final field in [_name, _address, _taxId, _payTo, _prefix]) {
      field.dispose();
    }
    super.dispose();
  }

  void _save() {
    context.read<BusinessCubit>().save(
      _initial.copyWith(
        name: _name.text.trim(),
        address: _address.text.trim(),
        taxId: _taxId.text.trim(),
        payTo: _payTo.text.trim(),
        prefix: _prefix.text.trim().toUpperCase(),
      ),
    );
    context
      ..pop<void>()
      ..toast('Letterhead updated');
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Letterhead',
    submitLabel: 'Save letterhead',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _name,
        decoration: const InputDecoration(labelText: 'Business name'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _address,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Address'),
      ),
      TextFormField(
        controller: _taxId,
        decoration: const InputDecoration(labelText: 'Tax number'),
      ),
      TextFormField(
        controller: _payTo,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'How clients pay you'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _prefix,
        maxLength: 6,
        onChanged: (_) => setState(() {}),
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: 'Invoice prefix',
          helperText:
              'Next number: ${_prefix.text.trim().toUpperCase()}-${context.nextInvoiceNumber().toString().padLeft(4, '0')}',
        ),
        validator: (v) =>
            RegExp(r'^[A-Za-z0-9]{1,6}$').hasMatch(v?.trim() ?? '')
            ? null
            : 'Use letters and digits only',
      ),
    ],
  );
}
