import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../../domain/planning.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import '../widgets/savings_panel.dart';
import '../widgets/save_loan_form.dart';
import '../widgets/value_slider.dart';
import 'debt_detail_page.dart';

/// Compares a tracked loan with a new rate, term and switching cost.
class RefinancePage extends StatefulWidget {
  const RefinancePage({super.key, this.debtId});

  final String? debtId;

  @override
  State<RefinancePage> createState() => _RefinancePageState();
}

class _RefinancePageState extends State<RefinancePage> {
  late String? _debtId = widget.debtId;
  double? _rate;
  int? _months;
  double _cost = 900;

  @override
  Widget build(BuildContext context) {
    final debts = context
        .watchDebts()
        .where((v) => !v.isPaidOff && v.monthsLeft != null)
        .toList();
    if (debts.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Refinance check')),
        body: const EmptyState(
          icon: Icons.swap_horiz_rounded,
          title: 'No loan to check',
          message: 'Add a loan you are paying off first.',
        ),
      );
    }
    final view =
        debts.where((v) => v.debt.id == _debtId).firstOrNull ?? debts.first;
    final left = view.monthsLeft!;
    final current = remainingLoan(view, left);
    final rate = _rate ?? (view.rate - 1).clamp(0, 25).toDouble();
    final months = _months ?? left;
    final offer = current.copyWith(
      annualRate: rate,
      months: months,
      fee: _cost,
    );
    final check = Refinance(current: current, offer: offer);
    final prefs = context.prefs;
    final saves = check.lifetimeSaving > 0;
    final breakEven = check.breakEvenMonth;
    return Scaffold(
      appBar: AppBar(title: const Text('Refinance check')),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: () =>
              context.sheet<void>((_) => SaveLoanForm(loan: offer)),
          child: const Text('Save this offer'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          DropdownButtonFormField<String>(
            initialValue: view.debt.id,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Loan to replace'),
            items: [
              for (final v in debts)
                DropdownMenuItem(
                  value: v.debt.id,
                  child: Text(
                    '${v.debt.name}, ${context.money(v.balance, decimals: 0)} at ${v.rate}%',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() {
              _debtId = v;
              _rate = null;
              _months = null;
            }),
          ),
          const SizedBox(height: 16),
          SavingsPanel(
            caption: saves ? 'Switching saves' : 'Switching costs you',
            amount: context.money(check.lifetimeSaving.abs(), decimals: 0),
            detail: breakEven == null
                ? 'The costs are never earned back'
                : 'Costs are earned back after ${formatTerm(breakEven)}',
          ),
          const SizedBox(height: 22),
          ValueSlider(
            label: 'New rate',
            value: rate,
            min: 0,
            max: 25,
            divisions: 250,
            unit: '%',
            format: (v) => '${Fmt.number(v, decimals: 2)}%',
            onChanged: (v) => setState(() => _rate = (v * 100).round() / 100),
          ),
          ValueSlider(
            label: 'New term',
            value: months.toDouble(),
            min: 6,
            max: 480,
            divisions: 79,
            unit: 'months',
            format: (v) => formatTerm(v.round()),
            onChanged: (v) => setState(() => _months = v.round()),
          ),
          ValueSlider(
            label: 'Fees and penalties',
            value: _cost,
            min: 0,
            max: 10000,
            divisions: 200,
            curved: true,
            format: (v) => prefs.money(v, decimals: 0),
            onChanged: (v) => setState(() => _cost = v),
          ),
          const SectionHeader('Side by side'),
          _Table(check: check),
          if (months > left && check.monthlySaving > 0 && !saves) ...[
            const SizedBox(height: 14),
            Notice(
              'The instalment drops only because you pay for ${formatTerm(months - left)} longer',
              icon: Icons.warning_amber_rounded,
              color: context.colors.error,
            ),
          ],
        ],
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({required this.check});

  final Refinance check;

  @override
  Widget build(BuildContext context) {
    final current = check.current;
    final offer = check.offer;
    return AppCard(
      child: Table(
        columnWidths: const {0: FlexColumnWidth(1.1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (final (i, (label, now, then)) in [
            ('', 'Now', 'New loan'),
            (
              'Instalment',
              context.money(current.emi),
              context.money(offer.emi),
            ),
            (
              'Interest to go',
              context.money(current.totalInterest, decimals: 0),
              context.money(offer.totalInterest, decimals: 0),
            ),
            (
              'Fees',
              context.money(0, decimals: 0),
              context.money(offer.fee, decimals: 0),
            ),
            ('Time left', formatTerm(current.months), formatTerm(offer.months)),
          ].indexed)
            TableRow(
              children: [
                for (final (column, text) in [label, now, then].indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: column == 0 ? TextAlign.start : TextAlign.end,
                      style: i == 0 || column > 0
                          ? context.text.titleSmall
                          : context.text.bodySmall,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
