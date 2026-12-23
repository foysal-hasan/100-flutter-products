import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';

/// Adds a contact, or edits the private details of [contact].
class ContactFormPage extends StatefulWidget {
  const ContactFormPage({super.key, this.contact});

  final Contact? contact;

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _handle = TextEditingController(text: widget.contact?.handle);
  late final _nickname = TextEditingController(text: widget.contact?.nickname);
  late final _note = TextEditingController(text: widget.contact?.note);

  bool get _isNew => widget.contact == null;

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _nickname.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Contact>>();
    final contact =
        (widget.contact ??
                Contact(
                  id: newId(),
                  name: _name.text.trim(),
                  handle: normalizeHandle(_handle.text),
                ))
            .copyWith(
              nickname: _nickname.text.trim(),
              note: _note.text.trim(),
              isSaved: true,
            );
    context.pop();
    await (_isNew ? cubit.add(contact) : cubit.update(contact));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_isNew ? 'New contact' : 'Edit contact')),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _save,
          child: Text(_isNew ? 'Add contact' : 'Save'),
        ),
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _name,
            enabled: _isNew,
            maxLength: _isNew ? 50 : null,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _handle,
            enabled: _isNew,
            autocorrect: false,
            validator: _isNew
                ? (v) => validateHandle(
                    v,
                    context.read<CollectionCubit<Contact>>().items,
                  )
                : null,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixText: '@',
            ),
          ),
          const SectionHeader('Only visible to you'),
          TextFormField(
            controller: _nickname,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Nickname',
              helperText: 'Shown instead of their name',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'Note',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    ),
  );
}
