import 'package:calcify/core/core.dart';

import '../../domain/finance.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';

class LoanPage extends StatefulWidget {
  const LoanPage({super.key});

  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> with NumberInputs {
  @override
  void initState() {
    super.initState();
    controllerOf('amount', '240,000');
    controllerOf('rate', '4.2');
    controllerOf('years', '25');
    controllerOf('extra', '0');
  }

  static String _span(int months) {
    final years = months ~/ 12;
    final rest = months % 12;
    return [
      if (years > 0) '$years ${years == 1 ? 'year' : 'years'}',
      if (rest > 0) '$rest ${rest == 1 ? 'month' : 'months'}',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final amount = centsOf('amount');
    final rate = numberOf('rate');
    final years = numberOf('years');
    final extra = centsOf('extra') ?? 0;
    final isValid =
        amount != null &&
        amount > 0 &&
        rate != null &&
        rate >= 0 &&
        rate <= 100 &&
        years != null &&
        years > 0 &&
        years <= 50;
    final months = isValid ? (years * 12).round() : 0;
    LoanPlan plan(int extraCents) => LoanPlan.of(
      amountCents: amount!,
      yearlyRate: rate!,
      months: months,
      extraCents: extraCents,
    );
    return ToolScaffold(
      title: 'Loan',
      children: [
        numberField('amount', 'Amount', prefix: '${settings.currency} '),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            Expanded(child: numberField('rate', 'Yearly rate', suffix: '%')),
            Expanded(child: numberField('years', 'Years')),
          ],
        ),
        const SizedBox(height: 12),
        numberField(
          'extra',
          'Extra each month',
          prefix: '${settings.currency} ',
        ),
        const SizedBox(height: 20),
        if (!isValid || months == 0)
          const InputHint(
            'Enter an amount, a rate up to 100% and 1 to 50 years.',
          )
        else
          _LoanResult(
            plan: plan(extra),
            base: extra == 0 ? null : plan(0),
            amount: amount,
            extra: extra,
            settings: settings,
            spanOf: _span,
          ),
      ],
    );
  }
}

class _LoanResult extends StatelessWidget {
  const _LoanResult({
    required this.plan,
    required this.base,
    required this.amount,
    required this.extra,
    required this.settings,
    required this.spanOf,
  });

  final LoanPlan plan;

  /// The same loan without extra payments, when there are any.
  final LoanPlan? base;
  final int amount;
  final int extra;
  final CalcSettings settings;
  final String Function(int months) spanOf;

  @override
  Widget build(BuildContext context) {
    final before = base;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnswerCard(
          label: 'Monthly payment',
          value: settings.money(plan.payment + extra),
          detail: 'Paid off in ${spanOf(plan.months)}',
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Row(
            children: [
              DonutChart(
                size: 96,
                thickness: 14,
                points: [
                  ChartPoint(
                    'Loan',
                    amount.toDouble(),
                    color: context.colors.primary,
                  ),
                  ChartPoint(
                    'Interest',
                    plan.interest.toDouble(),
                    color: context.colors.outline,
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Interest', style: context.text.bodySmall),
                    Text(
                      settings.money(plan.interest),
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('All together', style: context.text.bodySmall),
                    Text(
                      settings.money(amount + plan.interest),
                      style: context.text.titleLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (before != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AppCard(
              child: Text(
                'The extra saves '
                '${settings.money(before.interest - plan.interest)} in '
                'interest and ${spanOf(before.months - plan.months)}.',
                style: context.text.titleSmall,
              ),
            ),
          ),
        const SectionHeader('Left to pay by year'),
        AppCard(
          child: YearBars([amount, for (final y in plan.years) y.balance]),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              const _YearRow(
                'Year',
                'Repaid',
                'Interest',
                'Left',
                isHead: true,
              ),
              for (final y in plan.years) ...[
                const Divider(),
                _YearRow(
                  '${y.year}',
                  Fmt.number(y.principal / 100),
                  Fmt.number(y.interest / 100),
                  Fmt.number(y.balance / 100),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _YearRow extends StatelessWidget {
  const _YearRow(
    this.year,
    this.repaid,
    this.interest,
    this.left, {
    this.isHead = false,
  });

  final String year;
  final String repaid;
  final String interest;
  final String left;
  final bool isHead;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      children: [
        for (final (i, text) in [year, repaid, interest, left].indexed)
          Expanded(
            flex: i == 0 ? 2 : 3,
            child: Text(
              text,
              textAlign: i == 0 ? TextAlign.start : TextAlign.end,
              style: isHead
                  ? context.text.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    )
                  : context.text.bodyMedium,
            ),
          ),
      ],
    ),
  );
}
