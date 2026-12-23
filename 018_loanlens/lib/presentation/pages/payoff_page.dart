import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../cubits/calculator_cubit.dart';
import '../lens.dart';
import '../widgets/balance_chart.dart';
import '../widgets/kit.dart';
import '../widgets/savings_panel.dart';
import '../widgets/value_slider.dart';
import 'schedule_page.dart';

/// Effect of monthly extras and one-off payments on the calculator loan.
class PayoffPage extends StatelessWidget {
  const PayoffPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CalculatorCubit>();
    final CalculatorState(:loan, :extra, :lumps) = cubit.state;
    final savings = extraPaymentSavings(loan, extra, lumps: lumps);
    final regular = amortise(loan);
    final faster = amortise(loan, extra: extra, lumps: lumps);
    List<double> balances(List<Instalment> rows) => [
      loan.principal,
      for (final r in rows) r.balance,
    ];
    final prefs = context.prefs;
    return Scaffold(
      appBar: AppBar(title: const Text('Pay extra')),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: () => context.push<void>(
            SchedulePage(loan: loan, extra: extra, lumps: lumps),
          ),
          child: const Text('See the new schedule'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SavingsPanel(
            caption: 'Interest you keep',
            amount: context.money(savings.interestSaved, decimals: 0),
            detail: savings.monthsSaved > 0
                ? 'Debt-free ${formatTerm(savings.monthsSaved)} sooner'
                : 'Add an extra payment to finish sooner',
          ),
          const SizedBox(height: 22),
          ValueSlider(
            label: 'Extra each month',
            value: extra,
            min: 0,
            max: 2000,
            divisions: 80,
            format: (v) => prefs.money(v, decimals: 0),
            onChanged: cubit.setExtra,
          ),
          SectionHeader(
            'One-off payments',
            actionLabel: 'Add',
            onAction: () =>
                context.sheet<void>((_) => _LumpForm(months: loan.months)),
          ),
          if (lumps.isEmpty)
            Text(
              'A bonus or gift can go straight to the debt.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            ListCard(
              children: [
                for (final month in lumps.keys.toList()..sort())
                  ListTile(
                    title: Text(context.money(lumps[month]!)),
                    titleTextStyle: context.text.titleSmall,
                    subtitle: Text('In month $month'),
                    trailing: IconButton(
                      tooltip: 'Remove payment',
                      onPressed: () => cubit.removeLump(month),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
              ],
            ),
          const SectionHeader('What you still owe'),
          AppCard(
            child: BalanceChart(
              series: [
                BalanceSeries(
                  'Regular, ${formatTerm(regular.length)}',
                  balances(regular),
                  context.colors.tertiary,
                ),
                BalanceSeries(
                  'With extra, ${formatTerm(faster.length)}',
                  balances(faster),
                  context.colors.primary,
                  fill: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Based on ${context.money(loan.principal, decimals: 0)} at ${loan.annualRate}%. Check that your lender allows early repayment without a charge.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LumpForm extends StatefulWidget {
  const _LumpForm({required this.months});

  final int months;

  @override
  State<_LumpForm> createState() => _LumpFormState();
}

class _LumpFormState extends State<_LumpForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _month = TextEditingController(text: '12');

  @override
  void dispose() {
    _amount.dispose();
    _month.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CalculatorCubit>().addLump(
      int.parse(_month.text.trim()),
      MoneyField.parse(_amount.text),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('One-off payment', style: context.text.headlineSmall),
        MoneyField(
          controller: _amount,
          fieldKey: const ValueKey('lump_amount'),
          label: 'Amount',
          symbol: context.prefs.symbol,
        ),
        TextFormField(
          controller: _month,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Paid in month',
            helperText: '12 is one year after the start',
          ),
          validator: (v) => int.tryParse((v ?? '').trim()) == null
              ? 'Enter a whole month'
              : Validators.number(min: 1, max: widget.months)(v),
        ),
        FilledButton(onPressed: _save, child: const Text('Add payment')),
      ],
    ),
  );
}
