import 'package:pipeline_crm/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/company.dart';
import '../cubits/sales_desk.dart';
import '../widgets/form_fields.dart';

/// Pops with the id of the saved company.
class CompanyFormPage extends StatefulWidget {
  const CompanyFormPage({super.key, this.company});

  final Company? company;

  @override
  State<CompanyFormPage> createState() => _CompanyFormPageState();
}

class _CompanyFormPageState extends State<CompanyFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.company?.name);
  late final _industry = TextEditingController(text: widget.company?.industry);
  late final _city = TextEditingController(text: widget.company?.city);
  late var _size = widget.company?.size ?? CompanySize.small;

  @override
  void dispose() {
    _name.dispose();
    _industry.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final missing = Validators.required(value);
    if (missing != null) return missing;
    final taken = context.read<CollectionCubit<Company>>().items.any(
      (c) =>
          c.id != widget.company?.id &&
          c.name.toLowerCase() == value!.trim().toLowerCase(),
    );
    return taken ? 'This company already exists' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Company>>();
    final company = Company(
      id: widget.company?.id ?? newId(),
      name: _name.text.trim(),
      industry: _industry.text.trim(),
      city: _city.text.trim(),
      size: _size,
    );
    final isNew = widget.company == null;
    isNew ? cubit.add(company) : cubit.update(company);
    SalesDesk.of(
      context,
    ).log(AuditKind.contact, '${isNew ? 'Added' : 'Edited'} ${company.name}');
    context.pop(company.id);
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.company == null ? 'New company' : 'Edit company',
    formKey: _form,
    submitLabel: 'Save company',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Company name'),
        validator: _validateName,
      ),
      TextFormField(
        controller: _industry,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Industry'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _city,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'City'),
        validator: Validators.required,
      ),
      PickerField<CompanySize>(
        label: 'Employees',
        value: _size,
        options: {for (final s in CompanySize.values) s: s.label},
        onChanged: (s) => setState(() => _size = s ?? _size),
      ),
    ],
  );
}
