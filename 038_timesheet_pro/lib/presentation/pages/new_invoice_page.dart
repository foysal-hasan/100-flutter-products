import 'package:timesheet_pro/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/invoice.dart';
import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../cubits/prefs_cubit.dart';
import '../invoice_actions.dart';
import '../widgets/invoice_lines.dart';
import '../work_context.dart';
import 'invoice_page.dart';

/// Turns a client's unbilled time and expenses into an invoice.
class NewInvoicePage extends StatefulWidget {
  const NewInvoicePage({super.key, required this.clientId});

  final String clientId;

  @override
  State<NewInvoicePage> createState() => _NewInvoicePageState();
}

class _NewInvoicePageState extends State<NewInvoicePage> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  late final _tax = TextEditingController(
    text: '${context.read<PrefsCubit>().state.taxPercent}',
  );
  DateTime _until = DateTime.now().dateOnly;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    _tax.dispose();
    super.dispose();
  }

  Future<void> _pickUntil() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _until,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _until = date);
  }

  Invoice _draft(Client client, BillableWork work, Rounding rounding) {
    final issued = DateTime.now().dateOnly;
    return Invoice(
      id: newId(),
      number: nextInvoiceNumber(context.read<CollectionCubit<Invoice>>().items),
      clientId: client.id,
      issued: issued,
      due: DateTime(issued.year, issued.month, issued.day + client.termsDays),
      lines: work.lines(rounding),
      taxPercent: double.tryParse(_tax.text) ?? 0,
      note: _note.text.trim(),
    );
  }

  Future<void> _create(Invoice invoice, BillableWork work) async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final created = await issueInvoice(context, invoice, work);
    if (!mounted) return;
    if (!created) {
      setState(() => _busy = false);
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => InvoicePage(invoiceId: invoice.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final client = context.find<Client>(widget.clientId);
    if (client == null) return Scaffold(appBar: AppBar());
    final rounding = context.prefs.rounding;
    final work = BillableWork(
      client: client,
      projects: context.all<Project>(),
      entries: context.all<TimeEntry>(),
      expenses: context.all<Expense>(),
      until: _until,
    );
    final invoice = _draft(client, work, rounding);
    return Scaffold(
      appBar: AppBar(title: Text('Invoice for ${client.name}')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: work.isEmpty || _busy
              ? null
              : () => _create(invoice, work),
          child: Text(
            work.isEmpty ? 'Nothing to invoice' : 'Create ${invoice.reference}',
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.date_range_rounded),
                title: Text('Work up to ${Fmt.date(_until)}'),
                subtitle: Text(
                  '${countLabel(work.entries.length, 'entry', 'entries')}, '
                  '${countLabel(work.expenses.length, 'expense')}'
                  '${rounding == Rounding.none ? '' : ', rounded ${rounding.label.toLowerCase()}'}',
                ),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: _pickUntil,
              ),
            ),
            const SizedBox(height: 16),
            if (work.isEmpty)
              const AppCard(child: Text('No unbilled work up to this date.'))
            else
              InvoiceLines(invoice: invoice),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tax,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: Validators.number(min: 0, max: 100),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Tax (%)'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Note to the client',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Due ${Fmt.date(invoice.due)} (${client.termsDays} days). The '
              'time and expenses on this invoice are locked once it exists.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
