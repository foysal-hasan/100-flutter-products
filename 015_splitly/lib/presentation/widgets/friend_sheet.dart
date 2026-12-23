import 'package:splitly/core/core.dart';

import '../../domain/people.dart';
import '../book_context.dart';

/// Adds a person and pops their id, or edits [person].
class FriendSheet extends StatefulWidget {
  const FriendSheet({super.key, this.person});

  final Person? person;

  @override
  State<FriendSheet> createState() => _FriendSheetState();
}

class _FriendSheetState extends State<FriendSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.person?.name);
  late final _contact = TextEditingController(text: widget.person?.contact);

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final error = Validators.required(value);
    if (error != null) return error;
    final taken = context.readBook().people.any(
      (p) =>
          p.id != widget.person?.id &&
          p.name.toLowerCase() == value!.trim().toLowerCase(),
    );
    return taken ? 'You already have someone with this name' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Person>>();
    final person = Person(
      id: widget.person?.id ?? newId(),
      name: _name.text.trim(),
      contact: _contact.text.trim(),
    );
    final saved = await (widget.person == null
        ? cubit.add(person)
        : cubit.update(person));
    if (saved && mounted) context.pop(person.id);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.person == null ? 'New person' : 'Edit person',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          key: const ValueKey('person'),
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          validator: _validateName,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.sm),
        TextFormField(
          controller: _contact,
          decoration: const InputDecoration(
            labelText: 'Email or phone (optional)',
          ),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
