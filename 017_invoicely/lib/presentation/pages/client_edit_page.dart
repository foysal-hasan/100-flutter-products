import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../books.dart';
import '../cubits/business_cubit.dart';
import '../widgets/kit.dart';
import 'recurring_edit_page.dart';

class ClientEditPage extends StatefulWidget {
  const ClientEditPage({super.key, this.existing});

  final Client? existing;

  @override
  State<ClientEditPage> createState() => _ClientEditPageState();
}

class _ClientEditPageState extends State<ClientEditPage> {
  late final _company = TextEditingController(text: widget.existing?.company);
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _email = TextEditingController(text: widget.existing?.email);
  late final _phone = TextEditingController(text: widget.existing?.phone);
  late final _address = TextEditingController(text: widget.existing?.address);
  late final _rate = TextEditingController(
    text: widget.existing?.hourlyRate.toStringAsFixed(2),
  );
  late int _terms =
      widget.existing?.termDays ?? context.read<BusinessCubit>().state.termDays;

  @override
  void dispose() {
    for (final field in [_company, _name, _email, _phone, _address, _rate]) {
      field.dispose();
    }
    super.dispose();
  }

  void _save() {
    final cubit = context.store<Client>();
    final value = Client(
      id: widget.existing?.id ?? newId(),
      company: _company.text.trim(),
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      hourlyRate: MoneyField.parse(_rate.text),
      termDays: _terms,
    );
    widget.existing == null ? cubit.add(value) : cubit.update(value);
    context
      ..pop<void>()
      ..toast('${value.company} saved');
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: widget.existing == null ? 'New client' : 'Edit client',
    submitLabel: 'Save client',
    onSubmit: _save,
    children: [
      TextFormField(
        key: const ValueKey('client_company'),
        controller: _company,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Company'),
        validator: Validators.required,
      ),
      TextFormField(
        key: const ValueKey('client_name'),
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Contact person'),
        validator: Validators.required,
      ),
      TextFormField(
        key: const ValueKey('client_email'),
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email'),
        validator: Validators.email,
      ),
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Phone (optional)'),
      ),
      TextFormField(
        controller: _address,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Address (optional)'),
      ),
      MoneyField(
        controller: _rate,
        label: 'Hourly rate (optional)',
        symbol: context.business.symbol,
        optional: true,
        allowZero: true,
      ),
      TermsPicker(value: _terms, onChanged: (v) => setState(() => _terms = v)),
    ],
  );
}
