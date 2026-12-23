import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/invoice.dart';
import '../../domain/money.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../cubits/business_cubit.dart';
import '../widgets/kit.dart';
import '../widgets/line_editor.dart';
import 'invoice_detail_page.dart';

class InvoiceEditPage extends StatefulWidget {
  const InvoiceEditPage({super.key, this.existing, this.clientId});

  final Invoice? existing;
  final String? clientId;

  @override
  State<InvoiceEditPage> createState() => _InvoiceEditPageState();
}

class _InvoiceEditPageState extends State<InvoiceEditPage> {
  late String? _clientId = widget.existing?.clientId ?? widget.clientId;
  late final _totals = TotalsDraft(
    totals: widget.existing?.totals,
    taxPercent: context.read<BusinessCubit>().state.taxPercent,
  );
  late final _note = TextEditingController(text: widget.existing?.note);
  late DateTime _issued = widget.existing?.issued ?? DateTime.now().dateOnly;
  late DateTime _due = widget.existing?.due ?? _dueFor(_clientId);

  /// Work copied into the lines; linked to the invoice when it is saved.
  final _time = <TimeEntry>[];
  final _expenses = <Expense>[];

  @override
  void dispose() {
    _totals.dispose();
    _note.dispose();
    super.dispose();
  }

  DateTime _dueFor(String? clientId) {
    final days =
        context
            .read<CollectionCubit<Client>>()
            .byId(clientId ?? '')
            ?.termDays ??
        context.read<BusinessCubit>().state.termDays;
    return DateTime(_issued.year, _issued.month, _issued.day + days);
  }

  void _setClient(String? id) => setState(() {
    _clientId = id;
    _due = _dueFor(id);
  });

  void _import(List<TimeEntry> time, List<Expense> expenses) => setState(() {
    billWork(time, expenses).forEach(_totals.addItem);
    _time.addAll(time);
    _expenses.addAll(expenses);
  });

  void _save() {
    final existing = widget.existing;
    final invoice = Invoice(
      id: existing?.id ?? newId(),
      number: existing?.number ?? context.nextInvoiceNumber(),
      clientId: _clientId!,
      totals: _totals.value,
      issued: _issued,
      due: _due,
      note: _note.text.trim(),
      estimateId: existing?.estimateId,
      recurringId: existing?.recurringId,
    );
    final invoices = context.store<Invoice>();
    existing == null ? invoices.add(invoice) : invoices.update(invoice);
    final time = context.store<TimeEntry>();
    for (final t in _time) {
      time.update(t.onInvoice(invoice.id));
    }
    final expenses = context.store<Expense>();
    for (final e in _expenses) {
      expenses.update(e.onInvoice(invoice.id));
    }
    context.pop();
    if (existing == null) {
      context.push<void>(InvoiceDetailPage(id: invoice.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final time = context
        .watchAll<TimeEntry>()
        .where(
          (t) => t.isUnbilled && t.clientId == _clientId && !_time.contains(t),
        )
        .toList();
    final expenses = context
        .watchAll<Expense>()
        .where(
          (e) =>
              e.isUnbilled && e.clientId == _clientId && !_expenses.contains(e),
        )
        .toList();
    final unbilled = sumMoney([
      ...time.map((t) => t.amount),
      ...expenses.map((e) => e.amount),
    ]);
    return FormPage(
      title: widget.existing == null ? 'New invoice' : 'Edit invoice',
      submitLabel: 'Save draft',
      header: DraftTotal(_totals.value),
      onSubmit: _save,
      children: [
        ClientPicker(value: _clientId, onChanged: _setClient),
        if (_clientId != null && unbilled > 0)
          Notice(
            'Add ${context.money(unbilled)} of unbilled work'
            '${time.isEmpty ? '' : ', ${formatMinutes(time.fold(0, (sum, t) => sum + t.minutes))} tracked'}',
            icon: Icons.playlist_add_rounded,
            onTap: () => _import(time, expenses),
          ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: DateField(
                label: 'Issued',
                compact: true,
                value: _issued,
                onChanged: (d) => setState(() {
                  final terms = daysBetween(_issued, _due);
                  _issued = d;
                  _due = DateTime(d.year, d.month, d.day + terms);
                }),
              ),
            ),
            Expanded(
              child: DateField(
                label: 'Due',
                compact: true,
                value: _due,
                first: _issued,
                onChanged: (d) => setState(() => _due = d),
              ),
            ),
          ],
        ),
        LineItemsEditor(draft: _totals, onChanged: () => setState(() {})),
        TextFormField(
          controller: _note,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Note to client (optional)',
          ),
        ),
      ],
    );
  }
}
