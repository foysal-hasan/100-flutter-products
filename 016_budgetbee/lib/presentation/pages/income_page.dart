import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/kit.dart';

class IncomePage extends StatelessWidget {
  const IncomePage({super.key});

  @override
  Widget build(BuildContext context) {
    void create() => context.sheet<void>((_) => const IncomeForm());
    return Scaffold(
      appBar: AppBar(title: const Text('Income')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_income',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add income'),
      ),
      body: CollectionView<Income>(
        empty: EmptyState(
          icon: Icons.savings_outlined,
          title: 'No income yet',
          message: 'Money you add becomes ready to assign.',
          actionLabel: 'Add income',
          onAction: create,
        ),
        builder: (context, items) {
          final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
          final months = <DateTime, List<Income>>{};
          for (final income in sorted) {
            months.putIfAbsent(monthOf(income.date), () => []).add(income);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            children: [
              for (final MapEntry(:key, :value) in months.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          Fmt.pattern('MMMM y', key),
                          style: context.text.titleMedium,
                        ),
                      ),
                      Text(context.money(sumMoney(value.map((i) => i.amount)))),
                    ],
                  ),
                ),
                ListCard(
                  indent: 70,
                  children: [
                    for (final income in value)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                        ),
                        leading: IconBadge(
                          Icons.south_west_rounded,
                          color: context.colors.primary,
                        ),
                        title: Text(
                          income.source,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        titleTextStyle: context.text.titleSmall,
                        subtitle: Text(Fmt.weekday(income.date)),
                        trailing: Text(
                          '+${context.money(income.amount)}',
                          style: context.text.titleSmall,
                        ),
                        onTap: () => context.sheet<void>(
                          (_) => IncomeForm(existing: income),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class IncomeForm extends StatefulWidget {
  const IncomeForm({super.key, this.existing});

  final Income? existing;

  @override
  State<IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends State<IncomeForm> {
  final _form = GlobalKey<FormState>();
  late final _source = TextEditingController(text: widget.existing?.source);
  late final _amount = TextEditingController(
    text: widget.existing?.amount.toStringAsFixed(2),
  );
  late DateTime _date = widget.existing?.date ?? DateTime.now();

  @override
  void dispose() {
    _source.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final value = Income(
      id: widget.existing?.id ?? newId(),
      source: _source.text.trim(),
      amount: MoneyField.parse(_amount.text),
      date: _date,
    );
    final cubit = context.store<Income>();
    widget.existing == null ? cubit.add(value) : cubit.update(value);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.existing == null ? 'Add income' : 'Edit income',
                style: context.text.headlineSmall,
              ),
            ),
            if (widget.existing case final existing?)
              IconButton(
                tooltip: 'Delete income',
                onPressed: () => context
                  ..pop<void>()
                  ..removeWithUndo(existing, '${existing.source} deleted'),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        TextFormField(
          key: const ValueKey('income_source'),
          controller: _source,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Where from?'),
          validator: Validators.required,
        ),
        MoneyField(
          controller: _amount,
          fieldKey: const ValueKey('income_amount'),
          label: 'Amount',
          symbol: context.watch<PrefsCubit>().state.symbol,
        ),
        DateField(
          label: 'Received',
          value: _date,
          last: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
        FilledButton(onPressed: _save, child: const Text('Save income')),
      ],
    ),
  );
}
