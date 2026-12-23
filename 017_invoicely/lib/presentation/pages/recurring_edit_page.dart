import 'package:invoicely/core/core.dart';

import '../../domain/invoice.dart';
import '../../domain/recurring.dart';
import '../books.dart';
import '../cubits/business_cubit.dart';
import '../widgets/document_tiles.dart';
import '../widgets/kit.dart';
import '../widgets/line_editor.dart';

class RecurringEditPage extends StatefulWidget {
  const RecurringEditPage({super.key, this.existing});

  final RecurringInvoice? existing;

  @override
  State<RecurringEditPage> createState() => _RecurringEditPageState();
}

class _RecurringEditPageState extends State<RecurringEditPage> {
  late String? _clientId = widget.existing?.clientId;
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _totals = TotalsDraft(
    totals: widget.existing?.totals,
    taxPercent: context.read<BusinessCubit>().state.taxPercent,
  );
  late Cadence _cadence = widget.existing?.cadence ?? Cadence.monthly;
  late DateTime _nextOn = widget.existing?.nextOn ?? DateTime.now().dateOnly;
  late int _terms =
      widget.existing?.termDays ?? context.read<BusinessCubit>().state.termDays;
  late bool _paused = widget.existing?.paused ?? false;

  @override
  void dispose() {
    _title.dispose();
    _totals.dispose();
    super.dispose();
  }

  RecurringInvoice get _draft {
    final existing = widget.existing;
    return RecurringInvoice(
      id: existing?.id ?? newId(),
      title: _title.text.trim(),
      clientId: _clientId ?? '',
      totals: _totals.value,
      cadence: _cadence,
      nextOn: _nextOn,
      anchorDay: existing != null && existing.nextOn.isSameDay(_nextOn)
          ? existing.anchorDay
          : _nextOn.day,
      termDays: _terms,
      paused: _paused,
    );
  }

  void _save() {
    final cubit = context.store<RecurringInvoice>();
    widget.existing == null ? cubit.add(_draft) : cubit.update(_draft);
    context
      ..pop<void>()
      ..toast('Schedule saved');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    final created = existing == null
        ? const <InvoiceView>[]
        : context
              .watchInvoices()
              .where((v) => v.invoice.recurringId == existing.id)
              .toList();
    return FormPage(
      title: existing == null ? 'New schedule' : 'Edit schedule',
      submitLabel: 'Save schedule',
      header: DraftTotal(_totals.value),
      onSubmit: _save,
      actions: [
        if (existing != null)
          IconButton(
            tooltip: 'Delete schedule',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(existing, 'Schedule deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 4),
      ],
      children: [
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        ClientPicker(
          value: _clientId,
          onChanged: (v) => setState(() => _clientId = v),
        ),
        ChoiceChips<Cadence>(
          values: Cadence.values,
          selected: _cadence,
          labelOf: (c) => c.label,
          onSelected: (c) => setState(() => _cadence = c),
        ),
        DateField(
          label: 'Next invoice on',
          value: _nextOn,
          onChanged: (d) => setState(() => _nextOn = d),
        ),
        TermsPicker(
          value: _terms,
          onChanged: (v) => setState(() => _terms = v),
        ),
        Card(
          child: SwitchListTile(
            value: _paused,
            onChanged: (v) => setState(() => _paused = v),
            title: const Text('Paused'),
            subtitle: Text(
              _paused
                  ? 'No drafts are created'
                  : 'After that: ${Fmt.date(_draft.following)}',
            ),
          ),
        ),
        LineItemsEditor(draft: _totals, onChanged: () => setState(() {})),
        if (created.isNotEmpty) ...[
          const SectionHeader('Created so far', padding: EdgeInsets.zero),
          ListCard(
            indent: 28,
            children: [
              for (final v in created) InvoiceTile(view: v, showClient: false),
            ],
          ),
        ],
      ],
    );
  }
}

class TermsPicker extends StatelessWidget {
  const TermsPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
    initialValue: value,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Payment terms'),
    items: [
      for (final days in {...Business.termChoices, value})
        DropdownMenuItem(value: days, child: Text('Due after $days days')),
    ],
    onChanged: (v) => onChanged(v ?? value),
  );
}
