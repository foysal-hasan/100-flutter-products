import 'package:invoicely/core/core.dart';

import '../../domain/work.dart';
import '../books.dart';
import '../widgets/kit.dart';
import '../widgets/line_editor.dart';
import 'time_edit_page.dart';

class ExpenseEditPage extends StatefulWidget {
  const ExpenseEditPage({super.key, this.existing});

  final Expense? existing;

  @override
  State<ExpenseEditPage> createState() => _ExpenseEditPageState();
}

class _ExpenseEditPageState extends State<ExpenseEditPage> {
  late final _vendor = TextEditingController(text: widget.existing?.vendor);
  late final _amount = TextEditingController(
    text: widget.existing?.amount.toStringAsFixed(2),
  );
  late ExpenseCategory _category =
      widget.existing?.category ?? ExpenseCategory.software;
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late String? _clientId = widget.existing?.clientId;

  @override
  void dispose() {
    _vendor.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final cubit = context.store<Expense>();
    final value = Expense(
      id: widget.existing?.id ?? newId(),
      vendor: _vendor.text.trim(),
      category: _category,
      amount: MoneyField.parse(_amount.text),
      date: _date,
      clientId: _clientId,
    );
    widget.existing == null ? cubit.add(value) : cubit.update(value);
    context
      ..pop<void>()
      ..toast('Expense saved');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    if (existing?.invoiceId case final invoiceId?) {
      return BilledPage(
        title: existing!.vendor,
        rows: [
          ('Client', context.companyOf(existing.clientId)),
          ('Date', Fmt.date(existing.date)),
          ('Category', existing.category.label),
          ('Amount', context.money(existing.amount)),
        ],
        invoiceId: invoiceId,
      );
    }
    return FormPage(
      title: existing == null ? 'New expense' : 'Edit expense',
      submitLabel: 'Save expense',
      onSubmit: _save,
      actions: [
        if (existing != null)
          IconButton(
            tooltip: 'Delete expense',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(existing, 'Expense deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 4),
      ],
      children: [
        TextFormField(
          key: const ValueKey('expense_vendor'),
          controller: _vendor,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Paid to'),
          validator: Validators.required,
        ),
        MoneyField(
          controller: _amount,
          fieldKey: const ValueKey('expense_amount'),
          label: 'Amount',
          symbol: context.business.symbol,
        ),
        DropdownButtonFormField<ExpenseCategory>(
          initialValue: _category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            for (final c in ExpenseCategory.values)
              DropdownMenuItem(value: c, child: Text(c.label)),
          ],
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
        DateField(
          label: 'Date',
          value: _date,
          last: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
        ClientPicker(
          label: 'Charge to client (optional)',
          optional: true,
          value: _clientId,
          onChanged: (v) => setState(() => _clientId = v),
        ),
        Notice(
          _clientId == null
              ? 'Counts as your own business cost'
              : 'Offered as a line on the next invoice for ${context.companyOf(_clientId)}',
        ),
      ],
    );
  }
}
