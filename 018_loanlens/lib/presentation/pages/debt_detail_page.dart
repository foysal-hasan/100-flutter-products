import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../../domain/loan.dart';
import '../lens.dart';
import '../widgets/balance_chart.dart';
import '../widgets/kit.dart';
import '../widgets/payment_form.dart';
import '../widgets/rate_form.dart';
import 'debt_edit_page.dart';
import 'refinance_page.dart';
import 'schedule_page.dart';

class DebtDetailPage extends StatelessWidget {
  const DebtDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final view = context.watchDebts().where((v) => v.debt.id == id).firstOrNull;
    if (view == null) return const GonePage(what: 'Loan');
    final debt = view.debt;
    final months = view.monthsLeft;
    return Scaffold(
      appBar: AppBar(
        title: Text(debt.name),
        actions: [
          IconButton(
            tooltip: 'Edit loan',
            onPressed: () => context.push<void>(DebtEditPage(existing: debt)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete loan',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(debt, '${debt.name} removed'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: view.isPaidOff
          ? null
          : BottomBar(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.sheet<void>(
                        (_) => PaymentForm(view: view, isExtra: true),
                      ),
                      child: const Text('Pay extra'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          context.sheet<void>((_) => PaymentForm(view: view)),
                      child: const Text('Pay instalment'),
                    ),
                  ),
                ],
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _Header(view: view),
          if (!view.isPaidOff && months == null) ...[
            const SizedBox(height: 14),
            Notice(
              'The instalment only covers interest. Raise it to ever finish.',
              icon: Icons.warning_amber_rounded,
              color: context.colors.error,
              onTap: () => context.push<void>(DebtEditPage(existing: debt)),
            ),
          ],
          if (view.ledger.length > 1) ...[
            const SectionHeader('Balance so far'),
            AppCard(
              child: BalanceChart(
                height: 130,
                start: debt.firstDue,
                series: [
                  BalanceSeries(
                    'Still owed',
                    [
                      debt.openingBalance,
                      for (final row in view.ledger)
                        if (!row.payment.isExtra) row.balance,
                    ],
                    debtColor(context, debt.kind),
                    fill: true,
                  ),
                ],
              ),
            ),
          ],
          const SectionHeader('Terms'),
          ListCard(
            children: [
              InfoRow(label: 'Lender', value: debt.lender),
              InfoRow(
                label: 'Interest rate',
                value: '${Fmt.number(view.rate, decimals: 2)}%',
                onTap: () => context.sheet<void>((_) => RateForm(view: view)),
              ),
              InfoRow(label: 'Instalment', value: context.money(debt.payment)),
              InfoRow(
                label: 'Interest paid here',
                value: context.money(view.interestPaid),
              ),
              if (view.debtFreeOn case final date?)
                InfoRow(label: 'Debt-free', value: Fmt.pattern('MMMM y', date)),
            ],
          ),
          if (!view.isPaidOff && months != null) ...[
            const SizedBox(height: 14),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push<void>(
                      SchedulePage(loan: remainingLoan(view, months)),
                    ),
                    child: const Text('What is left'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push<void>(RefinancePage(debtId: debt.id)),
                    child: const Text('Refinance'),
                  ),
                ),
              ],
            ),
          ],
          const SectionHeader('Payments'),
          if (view.ledger.isEmpty)
            const Text('Payments you record appear here.')
          else
            ListCard(
              children: [
                for (final row in view.ledger.reversed) _LedgerTile(row: row),
              ],
            ),
        ],
      ),
    );
  }
}

/// The unpaid rest of a tracked debt as a plain loan.
Loan remainingLoan(DebtView view, int months) => Loan(
  id: view.debt.id,
  name: view.debt.name,
  principal: view.balance,
  annualRate: view.rate,
  months: months,
);

class _Header extends StatelessWidget {
  const _Header({required this.view});

  final DebtView view;

  @override
  Widget build(BuildContext context) {
    final tone = debtColor(context, view.debt.kind);
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        spacing: 18,
        children: [
          ProgressRing(
            value: view.progress,
            size: 96,
            thickness: 11,
            color: tone,
            child: view.isPaidOff
                ? Icon(Icons.check_rounded, color: tone, size: 36)
                : Text(
                    Fmt.percent(view.progress),
                    style: context.text.titleMedium,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  view.isPaidOff ? 'All paid back' : 'Still owed',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                FittedBox(
                  child: Text(
                    context.money(view.balance),
                    style: context.text.headlineMedium,
                  ),
                ),
                const SizedBox(height: 6),
                if (!view.isPaidOff)
                  Pill(
                    dueText(view),
                    color: view.isOverdue ? context.colors.error : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.row});

  final LedgerRow row;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.only(left: 16, right: 6),
    title: Text(context.money(row.payment.amount)),
    titleTextStyle: context.text.titleSmall,
    subtitle: Text(
      row.payment.isExtra
          ? '${Fmt.date(row.payment.date)} · extra'
          : '${Fmt.date(row.payment.date)} · ${context.money(row.interest)} interest',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.money(row.balance, decimals: 0),
          style: context.text.bodyMedium,
        ),
        IconButton(
          tooltip: 'Remove payment',
          onPressed: () =>
              context.removeWithUndo(row.payment, 'Payment removed'),
          icon: const Icon(Icons.close_rounded, size: 18),
        ),
      ],
    ),
  );
}
