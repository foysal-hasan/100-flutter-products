import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../widgets/form_fields.dart';

/// Pops with the id of the saved customer.
class CustomerFormPage extends StatefulWidget {
  const CustomerFormPage({super.key, this.customer});

  final Customer? customer;

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _note = TextEditingController(text: widget.customer?.note);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    String digits(String text) => text.replaceAll(RegExp(r'\D'), '');
    final number = digits(value ?? '');
    if (number.length < 7) return 'Enter a phone number';
    final taken = context.read<CollectionCubit<Customer>>().items.any(
      (c) => c.id != widget.customer?.id && digits(c.phone) == number,
    );
    return taken ? 'This number belongs to another customer' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Customer>>();
    final customer = Customer(
      id: widget.customer?.id ?? newId(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      points: widget.customer?.points ?? 0,
      note: _note.text.trim(),
    );
    widget.customer == null ? cubit.add(customer) : cubit.update(customer);
    context.pop(customer.id);
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.customer == null ? 'New customer' : 'Edit customer',
    formKey: _form,
    submitLabel: 'Save customer',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Name'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Phone'),
        validator: _validatePhone,
      ),
      TextFormField(
        controller: _note,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Note',
          hintText: 'Allergies or preferences',
        ),
      ),
    ],
  );
}
