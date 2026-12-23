import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../../domain/loan.dart';
import '../../domain/money.dart';
import '../../domain/planning.dart';
import '../cubits/prefs_cubit.dart';
import '../lens.dart';
import '../widgets/balance_chart.dart';
import '../widgets/kit.dart';
import '../widgets/savings_panel.dart';
import '../widgets/value_slider.dart';
import 'affordability_page.dart';
import 'debt_detail_page.dart';
import 'refinance_page.dart';

/// Order of attack for all tracked loans, plus the other planning tools.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Plan')),
    body: CollectionView<Debt>(
      builder: (context, _) {
        final debts = context.watchDebts();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _PayoffPlanView(debts: debts),
            const SectionHeader('More tools'),
            ListCard(
              indent: 70,
              children: [
                ListTile(
                  leading: IconBadge(
                    Icons.swap_horiz_rounded,
                    color: context.colors.primary,
                  ),
                  title: const Text('Refinance check'),
                  subtitle: const Text('Is a new rate worth the costs?'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(const RefinancePage()),
                ),
                ListTile(
                  leading: IconBadge(
                    Icons.house_siding_rounded,
                    color: context.colors.primary,
                  ),
                  title: const Text('What can I afford?'),
                  subtitle: const Text('Price range from your income'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(const AffordabilityPage()),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _PayoffPlanView extends StatelessWidget {
  const _PayoffPlanView({required this.debts});

  final List<DebtView> debts;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    final open = debts.where((d) => !d.isPaidOff).toList();
    if (open.isEmpty) {
      return const AppCard(
        child: EmptyState(
          icon: Icons.flag_outlined,
          title: 'No debts to plan',
          message: 'Loans you add under My loans get a payoff plan here.',
        ),
      );
    }
    final plan = planPayoff(
      debts,
      extra: prefs.planExtra,
      strategy: prefs.strategy,
    );
    if (plan == null) {
      return Notice(
        'At least one loan never ends at its current instalment. Raise it first.',
        icon: Icons.warning_amber_rounded,
        color: context.colors.error,
      );
    }
    final baseline = planPayoff(debts);
    final saved = baseline == null
        ? null
        : roundCents(baseline.interest - plan.interest);
    final now = DateTime.now();
    DateTime after(int months) => addMonths(now, months);
    final other = planPayoff(
      debts,
      extra: prefs.planExtra,
      strategy: PayoffStrategy.values.firstWhere((s) => s != prefs.strategy),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SavingsPanel(
          caption: 'All loans gone by',
          amount: Fmt.pattern('MMMM y', after(plan.months)),
          detail: saved == null || saved <= 0
              ? 'Add money each month to finish sooner'
              : '${context.money(saved, decimals: 0)} less interest, '
                    '${formatTerm(baseline!.months - plan.months)} sooner',
        ),
        const SizedBox(height: 22),
        ValueSlider(
          label: 'On top each month',
          value: prefs.planExtra,
          min: 0,
          max: 2000,
          divisions: 80,
          format: (v) => prefs.money(v, decimals: 0),
          onChanged: (v) => cubit.save(prefs.copyWith(planExtra: v)),
        ),
        const SizedBox(height: 6),
        SegmentedButton<PayoffStrategy>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: PayoffStrategy.avalanche,
              label: Text('Highest rate'),
            ),
            ButtonSegment(
              value: PayoffStrategy.snowball,
              label: Text('Smallest debt'),
            ),
          ],
          selected: {prefs.strategy},
          onSelectionChanged: (v) =>
              cubit.save(prefs.copyWith(strategy: v.first)),
        ),
        const SizedBox(height: 10),
        Text(
          _verdict(context, plan, other),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: BalanceChart(
            start: now,
            series: [
              if (baseline != null)
                BalanceSeries(
                  'As agreed',
                  baseline.balances,
                  context.colors.tertiary,
                ),
              BalanceSeries(
                'With this plan',
                plan.balances,
                context.colors.primary,
                fill: true,
              ),
            ],
          ),
        ),
        const SectionHeader('In this order'),
        ListCard(
          indent: 70,
          children: [
            for (final (i, step) in plan.steps.indexed)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                leading: CircleAvatar(
                  backgroundColor: debtColor(
                    context,
                    step.debt.kind,
                  ).withValues(alpha: 0.16),
                  child: Text(
                    '${i + 1}',
                    style: context.text.titleMedium?.copyWith(
                      color: debtColor(context, step.debt.kind),
                    ),
                  ),
                ),
                title: Text(
                  step.debt.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                titleTextStyle: context.text.titleSmall,
                subtitle: Text(
                  '${context.money(step.interest, decimals: 0)} interest to go',
                ),
                trailing: Text(
                  Fmt.pattern('MMM y', after(step.months)),
                  style: context.text.titleSmall,
                ),
                onTap: () =>
                    context.push<void>(DebtDetailPage(id: step.debt.id)),
              ),
          ],
        ),
      ],
    );
  }

  String _verdict(BuildContext context, PayoffPlan plan, PayoffPlan? other) {
    final strategy = context.prefs.strategy;
    if (other == null) return strategy.benefit;
    final difference = roundCents((plan.interest - other.interest).abs());
    if (difference < 1) return 'Both orders cost the same for your loans.';
    return plan.interest < other.interest
        ? 'Saves ${context.money(difference, decimals: 0)} more than the other order.'
        : 'Costs ${context.money(difference, decimals: 0)} more, but your first loan is gone in ${formatTerm(plan.steps.first.months)}.';
  }
}
