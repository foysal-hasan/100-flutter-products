import 'package:propertypro/core/core.dart';

import '../../domain/finance.dart';
import '../../domain/property.dart';
import '../market_scope.dart';
import '../widgets/money_widgets.dart';

/// Yearly loan balance, and what paying extra saves.
class RepaymentPage extends StatefulWidget {
  const RepaymentPage({super.key, required this.price});

  final int price;

  @override
  State<RepaymentPage> createState() => _RepaymentPageState();
}

class _RepaymentPageState extends State<RepaymentPage> {
  double _extra = 0;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final profile = market.prefs.profile;
    final loan = market.costOf(widget.price).loan.toDouble();
    List<YearBalance> plan(double extra) => amortisation(
      principal: loan,
      annualRate: profile.rate,
      years: profile.years,
      extra: extra,
    );
    double interest(List<YearBalance> p) =>
        p.fold(0, (sum, y) => sum + y.interest);
    final base = plan(0);
    final current = plan(_extra);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Repayment plan')),
      body: loan <= 0
          ? const EmptyState(
              icon: Icons.celebration_outlined,
              title: 'No loan needed',
              message: 'Your savings cover the whole price.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Loan balance', style: context.text.bodyMedium),
                      Text(dollars(loan), style: context.text.headlineMedium),
                      const SizedBox(height: Gap.lg),
                      LineChart(
                        height: 150,
                        values: [
                          loan,
                          for (final y in current) y.balance,
                          for (var i = current.length; i < base.length; i++)
                            0.0,
                        ],
                        labels: [
                          'Now',
                          'Year ${profile.years ~/ 2}',
                          'Year ${profile.years}',
                        ],
                      ),
                    ],
                  ),
                ),
                const SectionHeader('Pay a little more?'),
                AppCard(
                  child: Column(
                    children: [
                      ValueSlider(
                        label: 'Extra each month',
                        value: _extra,
                        text: dollars(_extra),
                        min: 0,
                        max: 2000,
                        divisions: 40,
                        onChanged: (v) => setState(() => _extra = v),
                      ),
                      AmountRow('Paid off in', '${current.length} years'),
                      AmountRow('Total interest', dollars(interest(current))),
                      if (_extra > 0)
                        AmountRow(
                          'You save',
                          '${dollars(interest(base) - interest(current))} and '
                              '${base.length - current.length} years',
                          strong: true,
                        ),
                    ],
                  ),
                ),
                const SectionHeader('Year by year'),
                Row(
                  children: [
                    SizedBox(width: 44, child: Text('Year', style: muted)),
                    for (final h in ['Repaid', 'Interest', 'Left'])
                      Expanded(
                        child: Text(h, textAlign: TextAlign.end, style: muted),
                      ),
                  ],
                ),
                const Divider(height: 16),
                for (final y in current)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(width: 44, child: Text('${y.year}')),
                        for (final v in [y.principal, y.interest, y.balance])
                          Expanded(
                            child: Text(
                              dollars(v),
                              textAlign: TextAlign.end,
                              style: context.text.bodyMedium,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
