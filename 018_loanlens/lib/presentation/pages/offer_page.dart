import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../cubits/calculator_cubit.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import '../widgets/loan_result.dart';
import '../widgets/save_loan_form.dart';
import 'debt_edit_page.dart';
import 'schedule_page.dart';

/// A saved offer in full.
class OfferPage extends StatelessWidget {
  const OfferPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final loan = context.watchAll<Loan>().where((l) => l.id == id).firstOrNull;
    if (loan == null) return const GonePage(what: 'Loan');
    return Scaffold(
      appBar: AppBar(
        title: Text(loan.name),
        actions: [
          IconButton(
            tooltip: 'Rename',
            onPressed: () => context.sheet<void>(
              (_) => SaveLoanForm(loan: loan, rename: true),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete loan',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(loan, '${loan.name} deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  context.read<CalculatorCubit>().load(loan);
                  AppShell.goTo(context, 0);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text('Adjust'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    context.push<void>(DebtEditPage(template: loan)),
                child: const Text('I took this loan'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          LoanLens(
            loan: loan,
            caption: loan.interestOnlyMonths > 0 ? 'At first' : 'Every month',
            headline: context.money(loan.firstPayment),
          ),
          const SizedBox(height: 20),
          ListCard(
            children: [
              InfoRow(
                label: 'Loan amount',
                value: context.money(loan.principal, decimals: 0),
              ),
              InfoRow(
                label: 'Interest rate',
                value: '${Fmt.number(loan.annualRate, decimals: 2)}%',
              ),
              InfoRow(
                label: 'True yearly cost',
                value: '${Fmt.number(effectiveRate(loan), decimals: 2)}%',
              ),
              InfoRow(label: 'Term', value: formatTerm(loan.months)),
              if (loan.interestOnlyMonths > 0)
                InfoRow(
                  label: 'After ${formatTerm(loan.interestOnlyMonths)}',
                  value: '${context.money(loan.emi)} a month',
                ),
              if (loan.finalPayment > 0)
                InfoRow(
                  label: 'Final payment',
                  value: context.money(loan.finalPayment, decimals: 0),
                ),
              InfoRow(
                label: 'Repayment schedule',
                value: '${loan.months} instalments',
                onTap: () => context.push<void>(SchedulePage(loan: loan)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Notice(
            'The true yearly cost includes the fee, so you can compare banks fairly',
          ),
        ],
      ),
    );
  }
}
