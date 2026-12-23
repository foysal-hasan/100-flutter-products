import 'package:meetly/core/core.dart';

import '../../domain/person.dart';

/// Adds a colleague or edits [person].
class PersonForm extends StatefulWidget {
  const PersonForm({super.key, this.person});

  final Person? person;

  @override
  State<PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<PersonForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.person?.name);
  late final _role = TextEditingController(text: widget.person?.role);
  late final _email = TextEditingController(text: widget.person?.email);

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Person>>();
    final person = Person(
      id: widget.person?.id ?? newId(),
      name: _name.text.trim(),
      role: _role.text.trim(),
      email: _email.text.trim(),
    );
    widget.person == null ? cubit.add(person) : cubit.update(person);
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
          widget.person == null ? 'Add person' : 'Edit person',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _role,
          decoration: const InputDecoration(labelText: 'Role'),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          validator: (v) =>
              (v ?? '').trim().isEmpty ? null : Validators.email(v),
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save person')),
      ],
    ),
  );
}
