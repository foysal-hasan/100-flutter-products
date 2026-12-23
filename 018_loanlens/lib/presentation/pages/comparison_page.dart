import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../../domain/money.dart';
import '../lens.dart';
import '../widgets/balance_chart.dart';
import '../widgets/kit.dart';
import 'offer_page.dart';

/// Two or three saved offers side by side.
class ComparisonPage extends StatelessWidget {
  const ComparisonPage({super.key, required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final loans = context
        .watchAll<Loan>()
        .where((l) => ids.contains(l.id))
        .toList();
    if (loans.length < 2) return const GonePage(what: 'Comparison');
    final colors = [
      context.colors.primary,
      context.colors.tertiary,
      const Color(0xFF8E4EC6),
    ];
    final sameAmount = loans.every((l) => l.principal == loans.first.principal);
    final byCost = [...loans]
      ..sort((a, b) => a.costOfCredit.compareTo(b.costOfCredit));
    final byPayment = [...loans]..sort((a, b) => a.emi.compareTo(b.emi));
    final saved = roundCents(
      byCost.last.costOfCredit - byCost.first.costOfCredit,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Side by side')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          AppCard(
            color: context.colors.primary.withValues(alpha: 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  '${byCost.first.name} is cheapest overall',
                  style: context.text.titleLarge,
                ),
                Text(
                  [
                    'It costs ${context.money(saved, decimals: 0)} less than ${byCost.last.name}.',
                    if (byPayment.first != byCost.first)
                      '${byPayment.first.name} has the lowest instalment.',
                    if (!sameAmount)
                      'The amounts differ, so look at the true yearly cost too.',
                  ].join(' '),
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _FactsTable(loans: loans, colors: colors),
          const SectionHeader('What you still owe'),
          AppCard(
            child: BalanceChart(
              series: [
                for (final (i, loan) in loans.indexed)
                  BalanceSeries(loan.name, [
                    loan.principal,
                    for (final r in amortise(loan)) r.balance,
                  ], colors[i]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FactsTable extends StatelessWidget {
  const _FactsTable({required this.loans, required this.colors});

  final List<Loan> loans;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    String whole(double value) => context.money(value, decimals: 0);
    final facts =
        <(String, double Function(Loan) read, String Function(double) show)>[
          ('Instalment', (l) => l.emi, context.money),
          ('Total interest', (l) => l.totalInterest, whole),
          ('Fee', (l) => l.fee, whole),
          ('Cost of credit', (l) => l.costOfCredit, whole),
          (
            'True yearly cost',
            effectiveRate,
            (v) => '${Fmt.number(v, decimals: 2)}%',
          ),
          ('Term', (l) => l.months.toDouble(), (v) => formatTerm(v.round())),
        ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final (i, loan) in loans.indexed)
                Expanded(
                  child: InkWell(
                    onTap: () => context.push<void>(OfferPage(id: loan.id)),
                    child: Column(
                      spacing: 6,
                      children: [
                        Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: colors[i],
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        Text(
                          loan.name,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          for (final (label, read, show) in facts) ...[
            const Divider(height: 18),
            Text(
              label,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            _FactRow(values: [for (final l in loans) read(l)], show: show),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// One fact for every loan; the lowest value is emphasised.
class _FactRow extends StatelessWidget {
  const _FactRow({required this.values, required this.show});

  final List<double> values;
  final String Function(double value) show;

  @override
  Widget build(BuildContext context) {
    final lowest = values.reduce((a, b) => a < b ? a : b);
    final differs = values.any((v) => v != lowest);
    return Row(
      spacing: 8,
      children: [
        for (final value in values)
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                if (differs && value == lowest)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: context.colors.primary,
                  ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      show(value),
                      style: context.text.titleMedium?.copyWith(
                        color: differs && value == lowest
                            ? context.colors.primary
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
