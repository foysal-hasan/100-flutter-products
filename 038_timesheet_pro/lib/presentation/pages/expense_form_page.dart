import 'package:timesheet_pro/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/project.dart';
import '../work_context.dart';
import 'invoice_page.dart';

/// Adds or edits an expense. Invoiced expenses are shown read-only.
class ExpenseFormPage extends StatefulWidget {
  const ExpenseFormPage({super.key, this.expense, this.projectId});

  final Expense? expense;
  final String? projectId;

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _form = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.expense?.description,
  );
  late final _amount = TextEditingController(
    text: widget.expense == null
        ? ''
        : (widget.expense!.cents / 100).toStringAsFixed(2),
  );
  late String? _projectId = widget.expense?.projectId ?? widget.projectId;
  late DateTime _date = widget.expense?.date ?? DateTime.now().dateOnly;
  late bool _billable = widget.expense?.billable ?? true;

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Expense>>();
    final expense = Expense(
      id: widget.expense?.id ?? newId(),
      projectId: _projectId!,
      date: _date,
      description: _description.text.trim(),
      cents: (double.parse(_amount.text.trim().replaceAll(',', '')) * 100)
          .round(),
      billable: _billable,
    );
    widget.expense == null ? cubit.add(expense) : cubit.update(expense);
    context.pop();
  }

  void _delete(Expense expense) {
    final cubit = context.read<CollectionCubit<Expense>>()..remove(expense.id);
    context
      ..undoable('Expense deleted', () => cubit.add(expense))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final expense = widget.expense;
    final locked = expense?.isInvoiced ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(expense == null ? 'New expense' : 'Expense'),
        actions: [
          if (expense != null && !locked)
            IconButton(
              tooltip: 'Delete expense',
              onPressed: () => _delete(expense),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: locked
            ? OutlinedButton(
                onPressed: () => context.push<void>(
                  InvoicePage(invoiceId: expense!.invoiceId),
                ),
                child: const Text('Open invoice'),
              )
            : FilledButton(onPressed: _save, child: const Text('Save expense')),
      ),
      body: AbsorbPointer(
        absorbing: locked,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validators.number(min: 0.01, max: 1000000),
                style: context.text.headlineSmall,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: context.prefs.currency,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                validator: Validators.required,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _projectId,
                decoration: const InputDecoration(labelText: 'Project'),
                validator: (v) => v == null ? 'Choose a project' : null,
                items: [
                  for (final p in context.all<Project>())
                    DropdownMenuItem(value: p.id, child: Text(p.name)),
                ],
                onChanged: (v) => setState(() => _projectId = v),
              ),
              const SizedBox(height: 6),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_rounded),
                title: Text(Fmt.date(_date)),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: _pickDate,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Charge to the client'),
                subtitle: const Text('Added to the next invoice'),
                value: _billable,
                onChanged: (v) => setState(() => _billable = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
