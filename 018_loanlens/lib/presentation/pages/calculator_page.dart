import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../cubits/calculator_cubit.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import '../widgets/loan_result.dart';
import '../widgets/options_form.dart';
import '../widgets/save_loan_form.dart';
import '../widgets/value_slider.dart';
import 'payoff_page.dart';
import 'schedule_page.dart';
import 'settings.dart';

class CalculatorPage extends StatelessWidget {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CalculatorCubit>();
    final state = cubit.state;
    final loan = state.loan;
    final result = state.result;
    final prefs = context.prefs;
    return Scaffold(
      appBar: AppBar(
        title: const Text('LoanLens'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const LensSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SegmentedButton<SolveFor>(
            showSelectedIcon: false,
            segments: [
              for (final s in SolveFor.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {state.solveFor},
            onSelectionChanged: (v) => cubit.setSolveFor(v.first),
          ),
          const SizedBox(height: 16),
          if (result == null)
            const SizedBox(
              height: 262,
              child: EmptyState(
                icon: Icons.trending_up_rounded,
                title: 'This never pays off',
                message:
                    'The payment is too close to the interest. Raise it or borrow less.',
              ),
            )
          else
            LoanLens(
              loan: result,
              caption: switch (state.solveFor) {
                SolveFor.payment => 'Every month',
                SolveFor.amount => 'You can borrow',
                SolveFor.term => 'Paid off in',
              },
              headline: switch (state.solveFor) {
                SolveFor.payment => context.money(result.firstPayment),
                SolveFor.amount => context.money(result.principal, decimals: 0),
                SolveFor.term => formatTerm(result.months),
              },
            ),
          if (result != null && result.interestOnlyMonths > 0) ...[
            const SizedBox(height: 14),
            Notice(
              'Rises to ${context.money(result.emi)} after ${formatTerm(result.interestOnlyMonths)}',
              icon: Icons.stairs_outlined,
            ),
          ],
          const SizedBox(height: 22),
          if (state.solveFor != SolveFor.amount)
            ValueSlider(
              label: 'Loan amount',
              value: loan.principal,
              min: 1000,
              max: CalculatorCubit.maxPrincipal,
              divisions: 999,
              curved: true,
              format: (v) => prefs.money(v, decimals: 0),
              onChanged: cubit.setPrincipal,
            ),
          if (state.solveFor != SolveFor.payment)
            ValueSlider(
              label: 'Monthly payment',
              value: state.budget,
              min: 50,
              max: 8000,
              divisions: 795,
              curved: true,
              format: (v) => prefs.money(v, decimals: 0),
              onChanged: cubit.setBudget,
            ),
          ValueSlider(
            label: 'Interest rate',
            value: loan.annualRate,
            min: 0,
            max: CalculatorCubit.maxRate,
            divisions: 250,
            unit: '%',
            format: (v) => '${Fmt.number(v, decimals: 2)}%',
            onChanged: cubit.setRate,
          ),
          if (state.solveFor != SolveFor.term)
            ValueSlider(
              label: 'Term',
              unit: 'months',
              value: loan.months.toDouble(),
              min: 6,
              max: CalculatorCubit.maxYears * 12,
              divisions: 79,
              format: (v) => formatTerm(v.round()),
              onChanged: (v) => cubit.setMonths(v.round()),
            ),
          if (state.solveFor == SolveFor.payment) const _OptionsRow(),
          const SizedBox(height: 14),
          if (result != null) ...[
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push<void>(SchedulePage(loan: result)),
                    child: const Text('Schedule'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      cubit.load(result);
                      context.push<void>(const PayoffPage());
                    },
                    child: const Text('Pay extra'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () =>
                  context.sheet<void>((_) => SaveLoanForm(loan: result)),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save to compare'),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionsRow extends StatelessWidget {
  const _OptionsRow();

  @override
  Widget build(BuildContext context) {
    final loan = context.watch<CalculatorCubit>().state.loan;
    final active = [
      if (loan.fee > 0) '${context.money(loan.fee, decimals: 0)} fee',
      if (loan.interestOnlyMonths > 0)
        '${loan.interestOnlyMonths} months interest-only',
      if (loan.finalPayment > 0)
        '${context.money(loan.finalPayment, decimals: 0)} at the end',
    ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      onTap: () => context.sheet<void>((_) => OptionsForm(loan: loan)),
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.tune_rounded, color: context.colors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Fees and special terms', style: context.text.titleSmall),
                Text(
                  active.isEmpty
                      ? 'Fee, interest-only months, final payment'
                      : active.join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
