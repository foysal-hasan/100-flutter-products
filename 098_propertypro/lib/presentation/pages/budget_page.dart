import 'package:propertypro/core/core.dart';

import '../../domain/finance.dart';
import '../../domain/property.dart';
import '../../domain/search.dart';
import '../cubits/prefs_cubit.dart';
import '../market_scope.dart';
import '../widgets/money_widgets.dart';
import 'repayment_page.dart';
import 'search_page.dart';

/// Affordability from the buyer's own numbers.
class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final cubit = context.read<PrefsCubit>();
    final p = market.prefs.profile;
    final budget = market.budget;
    final cost = market.costOf(budget);
    final matches = market.homes
        .where((h) => h.isActive && h.price <= budget)
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E40AF), Color(0xFF3B63D8)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You can afford up to',
                  style: context.text.bodyLarge?.copyWith(color: Colors.white),
                ),
                FittedBox(
                  child: Text(
                    budget == 0 ? 'Not yet' : dollars(budget),
                    style: context.text.displaySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  budget == 0
                      ? 'Your debts take the whole lending limit. Lower them '
                            'first.'
                      : '${dollars(cost.total)} a month, all in.',
                  style: context.text.bodyMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1E40AF),
                    minimumSize: const Size(64, 44),
                  ),
                  onPressed: matches == 0
                      ? null
                      : () => context.push<void>(
                          SearchPage(
                            title: 'Within budget',
                            initial: HomeFilter(
                              maxPrice: budget.clamp(
                                HomeFilter.lowest,
                                HomeFilter.highest,
                              ),
                              sort: HomeSort.priciest,
                            ),
                          ),
                        ),
                  child: Text('See $matches homes'),
                ),
              ],
            ),
          ),
          const SectionHeader('Your numbers'),
          AppCard(
            child: Column(
              children: [
                ValueSlider(
                  label: 'Household income a month',
                  value: p.income.toDouble(),
                  text: dollars(p.income),
                  min: 2000,
                  max: 30000,
                  divisions: 112,
                  onChanged: (v) =>
                      cubit.setProfile(p.copyWith(income: v.round())),
                ),
                ValueSlider(
                  label: 'Debt payments a month',
                  value: p.debts.toDouble(),
                  text: dollars(p.debts),
                  min: 0,
                  max: 5000,
                  divisions: 100,
                  onChanged: (v) =>
                      cubit.setProfile(p.copyWith(debts: v.round())),
                ),
                ValueSlider(
                  label: 'Savings for the deposit',
                  value: p.savings.toDouble(),
                  text: dollars(p.savings),
                  min: 0,
                  max: 600000,
                  divisions: 120,
                  onChanged: (v) =>
                      cubit.setProfile(p.copyWith(savings: v.round())),
                ),
              ],
            ),
          ),
          const SectionHeader('The loan'),
          AppCard(
            child: Column(
              children: [
                ValueSlider(
                  label: 'Interest rate',
                  value: p.rate,
                  text: '${p.rate.toStringAsFixed(1)}%',
                  min: 0,
                  max: 12,
                  divisions: 120,
                  onChanged: (v) =>
                      cubit.setProfile(p.copyWith(rate: (v * 10).round() / 10)),
                ),
                ValueSlider(
                  label: 'Term',
                  value: p.years.toDouble(),
                  text: '${p.years} years',
                  min: 5,
                  max: 40,
                  divisions: 7,
                  onChanged: (v) =>
                      cubit.setProfile(p.copyWith(years: v.round())),
                ),
              ],
            ),
          ),
          if (budget > 0) ...[
            SectionHeader(
              'At ${shortPrice(budget)}',
              actionLabel: 'Repayment plan',
              onAction: () => context.push<void>(RepaymentPage(price: budget)),
            ),
            MonthlyCostCard(cost),
          ],
          const SizedBox(height: Gap.md),
          Text(
            'Housing is kept to 28% of income, and housing with debts to 36%. '
            'Tax is estimated at '
            '${Fmt.percent(MonthlyCost.taxRate, decimals: 1)} and insurance at '
            '${Fmt.percent(MonthlyCost.insuranceRate, decimals: 2)} of the '
            'price a year. A lender may decide differently.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
