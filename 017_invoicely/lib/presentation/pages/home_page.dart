import 'package:invoicely/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../../domain/money.dart';
import '../../domain/reports.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../widgets/attention_list.dart';
import '../widgets/event_tile.dart';
import '../widgets/kit.dart';
import '../widgets/timer_card.dart';
import 'activity_page.dart';
import 'expense_edit_page.dart';
import 'invoice_edit_page.dart';
import 'settings.dart';
import 'time_edit_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${user?.name.split(' ').first ?? 'there'}'),
        actions: [
          IconButton(
            tooltip: 'Activity',
            onPressed: () => context.push<void>(const ActivityPage()),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const BusinessSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CollectionView<Invoice>(
        builder: (context, _) {
          final invoices = context.watchInvoices();
          final feed = activityFeed(invoices, context.watchAll<Estimate>());
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _OwedPanel(invoices: invoices),
              const SizedBox(height: 14),
              const _QuickActions(),
              const SizedBox(height: 14),
              const TimerCard(),
              const AttentionList(),
              SectionHeader(
                'Latest activity',
                actionLabel: feed.isEmpty ? null : 'See all',
                onAction: () => context.push<void>(const ActivityPage()),
              ),
              if (feed.isEmpty)
                const Text('Sent invoices and payments appear here.')
              else
                ListCard(
                  indent: 68,
                  children: [
                    for (final event in feed.take(4)) EventTile(event: event),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _OwedPanel extends StatelessWidget {
  const _OwedPanel({required this.invoices});

  final List<InvoiceView> invoices;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bands = receivables(invoices);
    final owed = sumMoney(bands.values);
    final late = roundCents(owed - bands[AgeBand.current]!);
    final paid = monthlyResults(
      context.watchAll<Payment>(),
      context.watchAll<Expense>(),
      now,
      count: 1,
    ).single.income;
    const white = Colors.white;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1D4ED8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clients owe you',
            style: context.text.bodyMedium?.copyWith(color: white),
          ),
          FittedBox(
            child: Text(
              context.money(owed),
              style: context.text.displaySmall?.copyWith(color: white),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (owed <= 0)
                    const Expanded(child: ColoredBox(color: Color(0x40FFFFFF)))
                  else
                    for (final (value, color) in [
                      (owed - late, const Color(0xFF93C5FD)),
                      (late, const Color(0xFFFCA5A5)),
                    ])
                      if (value > 0)
                        Expanded(
                          flex: (value / owed * 1000).ceil(),
                          child: ColoredBox(color: color),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (label, value, color) in [
                ('On time', owed - late, const Color(0xFF93C5FD)),
                ('Late', late, const Color(0xFFFCA5A5)),
                (
                  'Paid in ${Fmt.pattern('MMM', now)}',
                  paid,
                  const Color(0xFF86EFAC),
                ),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 5,
                        children: [
                          Icon(Icons.circle, size: 8, color: color),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall?.copyWith(
                                color: white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      FittedBox(
                        child: Text(
                          context.money(value, decimals: 0),
                          style: context.text.titleMedium?.copyWith(
                            color: white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      for (final (label, icon, page) in const [
        ('Invoice', Icons.note_add_outlined, InvoiceEditPage()),
        ('Time', Icons.more_time_rounded, TimeEditPage()),
        ('Expense', Icons.receipt_long_outlined, ExpenseEditPage()),
      ])
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 12),
            onTap: () => context.push<void>(page),
            child: Column(
              spacing: 4,
              children: [
                Icon(icon, color: context.colors.primary),
                Text(label, style: context.text.labelLarge),
              ],
            ),
          ),
        ),
    ],
  );
}
