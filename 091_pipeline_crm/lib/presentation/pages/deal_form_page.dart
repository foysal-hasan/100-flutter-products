import 'package:pipeline_crm/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/form_fields.dart';
import '../widgets/lookups.dart';
import 'contact_form_page.dart';

class DealFormPage extends StatefulWidget {
  const DealFormPage({super.key, this.deal, this.contactId});

  final Deal? deal;

  /// Preselected contact of a new deal.
  final String? contactId;

  @override
  State<DealFormPage> createState() => _DealFormPageState();
}

class _DealFormPageState extends State<DealFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.deal?.title);
  late final _value = TextEditingController(
    text: widget.deal?.value.toStringAsFixed(0),
  );
  late String? _contactId = widget.deal?.contactId ?? widget.contactId;
  late var _source = widget.deal?.source ?? LeadSource.inbound;
  late var _stage = widget.deal?.stage ?? DealStage.lead;
  late var _close =
      widget.deal?.closeDate ?? DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    _title.dispose();
    _value.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final old = widget.deal;
    final now = DateTime.now();
    final contact = context.read<CollectionCubit<Contact>>().byId(_contactId!)!;
    SalesDesk.of(context).saveDeal(
      Deal(
        id: old?.id ?? newId(),
        title: _title.text.trim(),
        contactId: contact.id,
        companyId: contact.companyId,
        ownerId: old?.ownerId ?? currentMemberId,
        value: double.parse(_value.text.replaceAll(',', '')),
        stage: _stage,
        closeDate: _close,
        createdAt: old?.createdAt ?? now,
        lastTouch: old?.lastTouch ?? now,
        source: _source,
        closedAt: old?.closedAt,
        lossReason: old?.lossReason,
      ),
    );
    context
      ..pop<void>()
      ..toast(old == null ? 'Deal created' : 'Deal saved');
  }

  Future<void> _newContact() async {
    final id = await context.push<String>(const ContactFormPage());
    if (id != null && mounted) setState(() => _contactId = id);
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<CollectionCubit<Contact>>().items.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return FormScaffold(
      title: widget.deal == null ? 'New deal' : 'Edit deal',
      formKey: _form,
      submitLabel: widget.deal == null ? 'Create deal' : 'Save changes',
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Deal name'),
          validator: Validators.required,
        ),
        TextFormField(
          controller: _value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Value',
            prefixText:
                '${context.watch<PreferencesCubit>().state.currency.symbol} ',
          ),
          validator: Validators.number(min: 1, max: 1e9),
        ),
        PickerField<String>(
          label: 'Contact',
          value: _contactId,
          options: {
            for (final c in contacts)
              c.id: '${c.name} · ${context.company(c.companyId)?.name ?? ''}',
          },
          onChanged: (id) => setState(() => _contactId = id),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _newContact,
            icon: const Icon(Icons.person_add_alt_rounded, size: 18),
            label: const Text('Add a new contact'),
          ),
        ),
        DateField(
          label: 'Expected close',
          value: _close,
          onChanged: (d) => setState(() => _close = d),
        ),
        PickerField<LeadSource>(
          label: 'Source',
          value: _source,
          options: {for (final s in LeadSource.values) s: s.label},
          onChanged: (s) => setState(() => _source = s ?? _source),
        ),
        if (widget.deal == null)
          PickerField<DealStage>(
            label: 'Stage',
            value: _stage,
            options: {
              for (final s in DealStage.open)
                s: '${s.label} (${Fmt.percent(s.probability)})',
            },
            onChanged: (s) => setState(() => _stage = s ?? _stage),
          ),
      ],
    );
  }
}
