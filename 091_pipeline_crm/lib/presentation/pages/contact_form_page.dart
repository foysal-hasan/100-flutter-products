import 'package:pipeline_crm/core/core.dart';

import '../../domain/company.dart';
import '../../domain/contact.dart';
import '../cubits/sales_desk.dart';
import '../widgets/form_fields.dart';
import '../widgets/people_tiles.dart';
import 'company_form_page.dart';

/// Pops with the id of the saved contact.
class ContactFormPage extends StatefulWidget {
  const ContactFormPage({super.key, this.contact, this.companyId});

  final Contact? contact;
  final String? companyId;

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _role = TextEditingController(text: widget.contact?.role);
  late final _email = TextEditingController(text: widget.contact?.email);
  late final _phone = TextEditingController(text: widget.contact?.phone);
  late var _companyId = widget.contact?.companyId ?? widget.companyId;
  late var _decides = widget.contact?.isDecisionMaker ?? false;

  @override
  void dispose() {
    for (final field in [_name, _role, _email, _phone]) {
      field.dispose();
    }
    super.dispose();
  }

  Contact? get _duplicate => findDuplicate(
    context.read<CollectionCubit<Contact>>().items,
    email: _email.text,
    phone: _phone.text,
    exceptId: widget.contact?.id,
  );

  void _save() {
    if (!_form.currentState!.validate() || _duplicate != null) return;
    final contact = Contact(
      id: widget.contact?.id ?? newId(),
      name: _name.text.trim(),
      companyId: _companyId!,
      role: _role.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      isDecisionMaker: _decides,
    );
    SalesDesk.of(context).saveContact(contact);
    context.pop(contact.id);
  }

  Future<void> _newCompany() async {
    final id = await context.push<String>(const CompanyFormPage());
    if (id != null && mounted) setState(() => _companyId = id);
  }

  @override
  Widget build(BuildContext context) {
    final companies = context.watch<CollectionCubit<Company>>().items.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final duplicate = _duplicate;
    return FormScaffold(
      title: widget.contact == null ? 'New contact' : 'Edit contact',
      formKey: _form,
      submitLabel: 'Save contact',
      onSubmit: duplicate == null ? _save : null,
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
          validator: Validators.required,
        ),
        PickerField<String>(
          label: 'Company',
          value: _companyId,
          options: {for (final c in companies) c.id: c.name},
          onChanged: (id) => setState(() => _companyId = id),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _newCompany,
            icon: const Icon(Icons.add_business_outlined, size: 18),
            label: const Text('Add a new company'),
          ),
        ),
        TextFormField(
          controller: _role,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Role'),
          validator: Validators.required,
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Email'),
          validator: Validators.email,
          onChanged: (_) => setState(() {}),
        ),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone'),
          validator: Validators.required,
          onChanged: (_) => setState(() {}),
        ),
        if (duplicate != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                'This person is already in your contacts',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.error,
                ),
              ),
              Card(child: ContactTile(duplicate)),
            ],
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Decision maker'),
          subtitle: const Text('Can approve the purchase'),
          value: _decides,
          onChanged: (v) => setState(() => _decides = v),
        ),
      ],
    );
  }
}
