import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../../domain/money.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import '../widgets/payment_form.dart';
import '../widgets/savings_panel.dart';
import 'debt_detail_page.dart';
import 'debt_edit_page.dart';
import 'upcoming_page.dart';

/// Loans the user is paying off right now.
class DebtsPage extends StatelessWidget {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context) {
    void create() => context.push<void>(const DebtEditPage());
    return Scaffold(
      appBar: AppBar(
        title: const Text('My loans'),
        actions: [
          IconButton(
            tooltip: 'Payment calendar',
            onPressed: () => context.push<void>(const UpcomingPage()),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Add a loan',
            onPressed: create,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CollectionView<Debt>(
        empty: EmptyState(
          icon: Icons.account_balance_outlined,
          title: 'No loans tracked',
          message: 'Add what you are paying off and see the day you are done.',
          actionLabel: 'Add a loan',
          onAction: create,
        ),
        builder: (context, _) {
          final views = context.watchDebts();
          final open = views.where((v) => !v.isPaidOff).toList()
            ..sort((a, b) => a.nextDue!.compareTo(b.nextDue!));
          final done = views.where((v) => v.isPaidOff).toList();
          final due = open
              .where((v) => v.daysUntilDue! <= context.prefs.dueSoonDays)
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _TotalPanel(views: views),
              if (due.isNotEmpty) ...[
                const SectionHeader('Pay next'),
                for (final view in due)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _DueCard(view: view),
                  ),
              ],
              if (open.isNotEmpty) ...[
                const SectionHeader('Paying off'),
                for (final view in open)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _DebtCard(view: view),
                  ),
              ],
              if (done.isNotEmpty) ...[
                const SectionHeader('Paid off'),
                for (final view in done)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _DebtCard(view: view),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TotalPanel extends StatelessWidget {
  const _TotalPanel({required this.views});

  final List<DebtView> views;

  @override
  Widget build(BuildContext context) {
    final open = views.where((v) => !v.isPaidOff);
    final owed = sumMoney(open.map((v) => v.balance));
    final start = sumMoney(views.map((v) => v.start));
    final monthly = sumMoney(open.map((v) => v.nextAmount));
    final share = start <= 0 ? 0.0 : (start - owed) / start;
    return SavingsPanel(
      caption: 'You still owe',
      amount: context.money(owed),
      detail: '${context.money(monthly, decimals: 0)} a month',
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 7,
          children: [
            LinearProgressIndicator(
              value: share.clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: context.colors.tertiary,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
            ),
            Text(
              '${Fmt.percent(share)} of everything you borrowed is paid back',
              style: context.text.bodySmall?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.view});

  final DebtView view;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    onTap: () => context.push<void>(DebtDetailPage(id: view.debt.id)),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                view.debt.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                '${context.money(view.nextAmount)} · ${dueText(view)}',
                style: context.text.bodySmall?.copyWith(
                  color: view.isOverdue
                      ? context.colors.error
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
          onPressed: () => context.sheet<void>((_) => PaymentForm(view: view)),
          child: const Text('Pay'),
        ),
      ],
    ),
  );
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.view});

  final DebtView view;

  @override
  Widget build(BuildContext context) {
    final debt = view.debt;
    final tone = debtColor(context, debt.kind);
    final free = view.debtFreeOn;
    return AppCard(
      onTap: () => context.push<void>(DebtDetailPage(id: debt.id)),
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              IconBadge(debtIcon(debt.kind), color: tone),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debt.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      '${debt.lender} · ${Fmt.number(view.rate, decimals: 1)}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    context.money(view.balance, decimals: 0),
                    style: context.text.titleMedium,
                  ),
                  Text(
                    view.isPaidOff
                        ? 'Done'
                        : free == null
                        ? 'Never at this pace'
                        : 'until ${Fmt.pattern('MMM y', free)}',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          LinearProgressIndicator(
            value: view.progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            color: tone,
            backgroundColor: tone.withValues(alpha: 0.16),
          ),
        ],
      ),
    );
  }
}
