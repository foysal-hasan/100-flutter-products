import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../../domain/money.dart';
import '../../domain/planning.dart';
import '../../domain/loan.dart';
import '../cubits/calculator_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import '../widgets/savings_panel.dart';
import '../widgets/value_slider.dart';

class AffordabilityPage extends StatefulWidget {
  const AffordabilityPage({super.key});

  @override
  State<AffordabilityPage> createState() => _AffordabilityPageState();
}

class _AffordabilityPageState extends State<AffordabilityPage> {
  double _savings = 30000;
  double _rate = 5.2;
  int _months = 300;
  bool _countDebts = true;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    final running = sumMoney(
      context
          .watchDebts()
          .where((d) => !d.isPaidOff && d.debt.kind != DebtKind.home)
          .map((d) => d.debt.payment),
    );
    Affordability at(double share) => Affordability(
      monthlyIncome: prefs.monthlyIncome,
      otherDebts: _countDebts ? running : 0,
      savings: _savings,
      annualRate: _rate,
      months: _months,
      share: share,
    );
    final result = at(prefs.debtShare);
    return Scaffold(
      appBar: AppBar(title: const Text('What can I afford?')),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: result.loan < 1000
              ? null
              : () {
                  context.read<CalculatorCubit>().load(result.toLoan());
                  AppShell.goTo(context, 0);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
          child: const Text('Open in calculator'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SavingsPanel(
            caption: 'Up to a price of',
            amount: context.money(result.price, decimals: 0),
            detail: result.payment <= 0
                ? 'Your loans already use this share of your income'
                : '${context.money(result.loan, decimals: 0)} loan, ${context.money(result.payment, decimals: 0)} a month',
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              for (final MapEntry(key: share, value: label)
                  in Prefs.shares.entries)
                Expanded(
                  child: _ShareCard(
                    label: label.split(',').first,
                    price: at(share).price,
                    selected: share == prefs.debtShare,
                    onTap: () => cubit.save(prefs.copyWith(debtShare: share)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          ValueSlider(
            label: 'Monthly income',
            value: prefs.monthlyIncome,
            min: 500,
            max: 30000,
            divisions: 295,
            curved: true,
            format: (v) => prefs.money(v, decimals: 0),
            onChanged: (v) => cubit.save(prefs.copyWith(monthlyIncome: v)),
          ),
          ValueSlider(
            label: 'Own savings',
            value: _savings,
            min: 0,
            max: 500000,
            divisions: 500,
            curved: true,
            format: (v) => prefs.money(v, decimals: 0),
            onChanged: (v) => setState(() => _savings = v),
          ),
          ValueSlider(
            label: 'Interest rate',
            value: _rate,
            min: 0,
            max: 15,
            divisions: 150,
            unit: '%',
            format: (v) => '${Fmt.number(v, decimals: 1)}%',
            onChanged: (v) => setState(() => _rate = v),
          ),
          ValueSlider(
            label: 'Term',
            value: _months.toDouble(),
            min: 60,
            max: 480,
            divisions: 35,
            unit: 'months',
            format: (v) => formatTerm(v.round()),
            onChanged: (v) => setState(() => _months = v.round()),
          ),
          if (running > 0)
            Card(
              child: SwitchListTile(
                value: _countDebts,
                onChanged: (v) => setState(() => _countDebts = v),
                title: const Text('Count my other loans'),
                subtitle: Text(
                  '${context.money(running, decimals: 0)} a month, without your home loan',
                ),
              ),
            ),
          const SizedBox(height: 14),
          Text(
            'Buying costs, taxes and insurance are not included. A lender may decide differently.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({
    required this.label,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: AppCard(
      padding: const EdgeInsets.all(12),
      color: selected ? context.colors.primary.withValues(alpha: 0.13) : null,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            child: Text(
              '${context.prefs.symbol}${Fmt.compact(price)}',
              style: context.text.titleMedium,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall,
          ),
        ],
      ),
    ),
  );
}
