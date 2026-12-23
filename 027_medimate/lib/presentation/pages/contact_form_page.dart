import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../widgets/care_style.dart';
import '../widgets/fields.dart';

class ContactFormPage extends StatefulWidget {
  const ContactFormPage({super.key, this.contact});

  final CareContact? contact;

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _specialty = TextEditingController(
    text: widget.contact?.specialty,
  );
  late final _phone = TextEditingController(text: widget.contact?.phone);
  late final _address = TextEditingController(text: widget.contact?.address);
  late ContactKind _kind = widget.contact?.kind ?? ContactKind.doctor;

  @override
  void dispose() {
    for (final c in [_name, _specialty, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final contact = CareContact(
      id: widget.contact?.id ?? newId(),
      kind: _kind,
      name: _name.text.trim(),
      specialty: _specialty.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
    );
    final cubit = context.read<CollectionCubit<CareContact>>();
    context.pop<void>();
    await (widget.contact == null ? cubit.add(contact) : cubit.update(contact));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.contact == null ? 'New contact' : 'Edit contact'),
    ),
    bottomNavigationBar: BottomAction(label: 'Save contact', onPressed: _save),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          WrapChoice<ContactKind>(
            values: ContactKind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            iconOf: contactIcon,
            onSelected: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _name,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _specialty,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: _kind == ContactKind.doctor
                  ? 'Specialty'
                  : 'Opening hours',
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _address,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Address'),
          ),
        ],
      ),
    ),
  );
}
