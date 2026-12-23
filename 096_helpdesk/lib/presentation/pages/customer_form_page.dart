import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../desk.dart';

/// Creates or edits a customer. Pops the customer id.
class CustomerFormPage extends StatefulWidget {
  const CustomerFormPage({super.key, this.customer});

  final Customer? customer;

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _company = TextEditingController(text: widget.customer?.company);
  late final _email = TextEditingController(text: widget.customer?.email);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _note = TextEditingController(text: widget.customer?.note);
  late Plan _plan = widget.customer?.plan ?? Plan.starter;

  @override
  void dispose() {
    for (final c in [_name, _company, _email, _phone, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _uniqueEmail(String? value) {
    final invalid = Validators.email(value);
    if (invalid != null) return invalid;
    final taken = Desk.read(context).customers.any(
      (c) =>
          c.id != widget.customer?.id &&
          c.email.toLowerCase() == value!.trim().toLowerCase(),
    );
    return taken ? 'Another customer uses this email' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final customer = Customer(
      id: widget.customer?.id ?? newId(),
      name: _name.text.trim(),
      company: _company.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      note: _note.text.trim(),
      plan: _plan,
      since: widget.customer?.since ?? DateTime.now(),
    );
    final cubit = context.read<CollectionCubit<Customer>>();
    widget.customer == null ? cubit.add(customer) : cubit.update(customer);
    context
      ..pop(customer.id)
      ..toast('${customer.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.customer == null ? 'New customer' : 'Edit customer'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (final (controller, label, validator, keyboard) in [
            (_name, 'Full name', Validators.required, TextInputType.name),
            (_company, 'Company', Validators.required, TextInputType.text),
            (_email, 'Email', _uniqueEmail, TextInputType.emailAddress),
            (_phone, 'Phone (optional)', null, TextInputType.phone),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: TextFormField(
                controller: controller,
                validator: validator,
                keyboardType: keyboard,
                textCapitalization: controller == _email
                    ? TextCapitalization.none
                    : TextCapitalization.words,
                decoration: InputDecoration(labelText: label),
              ),
            ),
          Text('Plan', style: context.text.titleMedium),
          const SizedBox(height: Gap.sm),
          ChoiceChips<Plan>(
            values: Plan.values,
            selected: _plan,
            labelOf: (p) => p.label,
            onSelected: (p) => setState(() => _plan = p),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _note,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Note for agents (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save customer')),
        ],
      ),
    ),
  );
}
