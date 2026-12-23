import 'package:calendo/core/core.dart';

import '../../domain/contact.dart';

/// Sheet that adds a contact, or edits [contact].
class ContactForm extends StatefulWidget {
  const ContactForm({super.key, this.contact});

  final Contact? contact;

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _email = TextEditingController(text: widget.contact?.email);
  late final _role = TextEditingController(text: widget.contact?.role);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _role.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final taken = context.read<CollectionCubit<Contact>>().items.any(
      (c) =>
          c.id != widget.contact?.id &&
          c.email.toLowerCase() == value?.trim().toLowerCase(),
    );
    return Validators.email(value) ??
        (taken ? 'Someone already uses this email' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final existing = widget.contact;
    final contact = Contact(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      email: _email.text.trim(),
      role: _role.text.trim(),
      busy: existing?.busy ?? const [],
    );
    final cubit = context.read<CollectionCubit<Contact>>();
    existing == null ? cubit.add(contact) : cubit.update(contact);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.contact == null ? 'Add person' : 'Edit person',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        TextFormField(
          controller: _role,
          decoration: const InputDecoration(labelText: 'Role or relation'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save person')),
      ],
    ),
  );
}
