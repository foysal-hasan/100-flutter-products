import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';

class ClientFormPage extends StatefulWidget {
  const ClientFormPage({super.key, this.client});

  final Client? client;

  @override
  State<ClientFormPage> createState() => _ClientFormPageState();
}

class _ClientFormPageState extends State<ClientFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.client?.name);
  late final _contact = TextEditingController(text: widget.client?.contact);
  late final _email = TextEditingController(text: widget.client?.email);
  late final _address = TextEditingController(text: widget.client?.address);
  late int _terms = widget.client?.termsDays ?? 14;

  @override
  void dispose() {
    for (final c in [_name, _contact, _email, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Client>>();
    final client = Client(
      id: widget.client?.id ?? newId(),
      name: _name.text.trim(),
      contact: _contact.text.trim(),
      email: _email.text.trim(),
      address: _address.text.trim(),
      termsDays: _terms,
    );
    widget.client == null ? cubit.add(client) : cubit.update(client);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.client == null ? 'New client' : 'Edit client'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(onPressed: _save, child: const Text('Save client')),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Company'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _contact,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Contact person'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? null : Validators.email(v),
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _address,
            decoration: const InputDecoration(labelText: 'Billing address'),
          ),
          const SectionHeader('Payment terms'),
          ChoiceChips<int>(
            values: {7, 14, 30, 60, _terms}.toList()..sort(),
            selected: _terms,
            labelOf: (d) => '$d days',
            onSelected: (d) => setState(() => _terms = d),
          ),
        ],
      ),
    ),
  );
}
