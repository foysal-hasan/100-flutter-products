import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry.dart';
import '../../domain/insights.dart';
import '../books_context.dart';
import '../cubits/period_cubit.dart';
import '../widgets/insight_sections.dart';
import '../widgets/period_switcher.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  bool _income = false;
  int _months = 6;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Entry>(
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Expenses')),
              ButtonSegment(value: true, label: Text('Income')),
            ],
            selected: {_income},
            onSelectionChanged: (value) =>
                setState(() => _income = value.first),
          ),
          const SizedBox(height: Gap.lg),
          _Report(
            books: context.watchBooks(),
            income: _income,
            months: _months,
            onMonths: (value) => setState(() => _months = value),
          ),
        ],
      ),
    ),
  );
}

class _Report extends StatelessWidget {
  const _Report({
    required this.books,
    required this.income,
    required this.months,
    required this.onMonths,
  });

  final Books books;
  final bool income;
  final int months;
  final ValueChanged<int> onMonths;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final now = DateTime.now();
    final current = prefs.periodOf(now);
    final periods = current.trailing(months);
    final ledgers = [for (final p in periods) books.ledger.within(p)];
    final totals = [for (final l in ledgers) l.total(income: income)];
    final average = totals.fold<double>(0, (s, v) => s + v) / months;
    final comparison = PeriodComparison(books.ledger, current, now);
    final range = books.ledger.where(
      (e) => !e.date.isBefore(periods.first.start),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Average per month',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      prefs.money(average),
                      style: context.text.displaySmall,
                    ),
                  ),
                ],
              ),
            ),
            ChoiceChips<int>(
              values: const [3, 6],
              labelOf: (m) => '$m mo',
              selected: months,
              onSelected: onMonths,
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        BarChart(
          height: 190,
          highlight: periods.length - 1,
          format: (value) => prefs.money(value, whole: true),
          points: [
            for (final (i, p) in periods.indexed)
              ChartPoint(p.shortLabel, totals[i]),
          ],
        ),
        const SizedBox(height: Gap.lg),
        PaceCard(comparison: comparison, income: income),
        MoversSection(
          movers: comparison.movers(income: income),
          books: books,
          income: income,
        ),
        if (!income) WeekdaySection(averages: weekdayAverages(range)),
        TopMerchants(
          title: income ? 'Biggest payers' : 'Top merchants',
          merchants: range.byMerchant(income: income).take(5).toList(),
          ledger: range,
        ),
        const SectionHeader('Month by month'),
        for (final (i, p) in periods.indexed.toList().reversed)
          MonthRow(
            label: p.label,
            ledger: ledgers[i],
            onTap: () {
              context.read<PeriodCubit>().select(i - periods.length + 1);
              AppShell.goTo(context, 0);
            },
          ),
      ],
    );
  }
}
