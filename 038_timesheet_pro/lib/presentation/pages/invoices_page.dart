import 'package:timesheet_pro/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/invoice.dart';
import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../widgets/entry_tile.dart';
import '../widgets/invoice_tile.dart';
import '../work_context.dart';
import 'expenses_page.dart';
import 'new_invoice_page.dart';

/// Unbilled work per client, and every invoice with its state.
class InvoicesPage extends StatefulWidget {
  const InvoicesPage({super.key});

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  InvoiceStatus? _status;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final invoices = context.all<Invoice>();
    final totals = invoiceTotals(invoices, now);
    final prefs = context.prefs;
    final ready = [
      for (final client in context.all<Client>())
        (
          client,
          BillableWork(
            client: client,
            projects: context.all<Project>(),
            entries: context.all<TimeEntry>(),
            expenses: context.all<Expense>(),
          ),
        ),
    ].where((r) => !r.$2.isEmpty).toList();
    int amount(BillableWork work) =>
        work.lines(prefs.rounding).fold(0, (sum, l) => sum + l.cents);
    final shown =
        invoices
            .where((i) => _status == null || i.status(now) == _status)
            .toList()
          ..sort((a, b) => b.number.compareTo(a.number));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoices'),
        actions: [
          IconButton(
            tooltip: 'Expenses',
            onPressed: () => context.push<void>(const ExpensesPage()),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Invoice>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Row(
              spacing: 10,
              children: [
                for (final (label, cents, color) in [
                  (
                    'Unbilled',
                    ready.fold(0, (sum, r) => sum + amount(r.$2)),
                    context.colors.primary,
                  ),
                  (
                    'Awaiting',
                    totals[InvoiceStatus.sent]!,
                    statusColors[InvoiceStatus.sent]!,
                  ),
                  (
                    'Overdue',
                    totals[InvoiceStatus.overdue]!,
                    statusColors[InvoiceStatus.overdue]!,
                  ),
                ])
                  Expanded(
                    child: _Figure(
                      label: label,
                      value: context.money(cents, whole: true),
                      color: color,
                    ),
                  ),
              ],
            ),
            if (ready.isNotEmpty) ...[
              const SectionHeader('Ready to invoice'),
              ListCard(
                children: [
                  for (final (client, work) in ready)
                    ListTile(
                      leading: Avatar(client.name, size: 38),
                      title: Text(client.name),
                      subtitle: Text(
                        [
                          formatHours(totalTime(work.entries)),
                          if (work.expenses.isNotEmpty)
                            countLabel(work.expenses.length, 'expense'),
                        ].join(', '),
                      ),
                      trailing: Text(
                        context.money(amount(work)),
                        style: context.text.titleSmall,
                      ),
                      onTap: () => context.push<void>(
                        NewInvoicePage(clientId: client.id),
                      ),
                    ),
                ],
              ),
            ],
            const SectionHeader('All invoices'),
            ChoiceChips<InvoiceStatus?>(
              values: const [null, ...InvoiceStatus.values],
              selected: _status,
              labelOf: (s) => s?.label ?? 'All',
              onSelected: (s) => setState(() => _status = s),
            ),
            const SizedBox(height: 12),
            if (shown.isEmpty)
              AppCard(
                child: Text(
                  _status == null
                      ? 'Your first invoice will appear here.'
                      : 'No ${_status!.label.toLowerCase()} invoices.',
                ),
              )
            else
              ListCard(children: [for (final i in shown) InvoiceTile(i)]),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.bodySmall),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: context.text.titleLarge),
        ),
      ],
    ),
  );
}
