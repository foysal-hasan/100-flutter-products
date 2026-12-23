import 'package:budgetbee/core/core.dart';

import '../../domain/bill.dart';
import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../widgets/bill_tile.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import '../widgets/spend_tile.dart';
import 'bill_edit_page.dart';
import 'envelope_detail_page.dart';

class BillDetailPage extends StatelessWidget {
  const BillDetailPage({super.key, required this.id});

  final String id;

  /// Records the expense and moves the due date on; undo reverses both.
  void _pay(BuildContext context, Bill bill) {
    final spends = context.store<Spend>();
    final bills = context.store<Bill>();
    final payment = bill.payment(newId(), DateTime.now());
    spends.add(payment);
    bills.update(bill.advanced());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${bill.name} paid'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              spends.remove(payment.id);
              bills.update(bill);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bill = context.watchAll<Bill>().where((b) => b.id == id).firstOrNull;
    if (bill == null) return const GonePage(what: 'Bill');
    final now = DateTime.now();
    final book = context.watchBook();
    final status = book.month(now).of(bill.envelopeId);
    final envelope = status?.envelope;
    final payments = book.spends.where((s) => s.billId == id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final short = roundCents(bill.amount - (status?.available ?? 0));
    final bills = context.store<Bill>();
    return Scaffold(
      appBar: AppBar(
        title: Text(bill.name),
        actions: [
          IconButton(
            tooltip: 'Edit bill',
            onPressed: () => context.push<void>(BillEditPage(existing: bill)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete bill',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(bill, '${bill.name} deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pill(
                  dueLabel(bill, now),
                  color: bill.isOverdue(now) ? context.colors.error : null,
                ),
                const SizedBox(height: 10),
                Text(
                  context.money(bill.amount),
                  style: context.text.displaySmall,
                ),
                Text(
                  '${bill.cadence.label} · about ${context.money(bill.monthlyCost)} a month',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!bill.paused && envelope != null)
            Notice(
              short > 0
                  ? '${envelope.name} is ${context.money(short)} short for this bill'
                  : '${envelope.name} has enough to pay this',
              icon: short > 0
                  ? Icons.warning_amber_rounded
                  : Icons.check_circle_outline_rounded,
              color: short > 0 ? context.colors.error : null,
              onTap: () =>
                  context.push<void>(EnvelopeDetailPage(id: envelope.id)),
            ),
          const SectionHeader('Schedule'),
          ListCard(
            children: [
              InfoRow(
                label: 'Envelope',
                value: envelope?.name ?? 'Removed envelope',
                color: toneOf(context, envelope),
                onTap: envelope == null
                    ? null
                    : () => context.push<void>(
                        EnvelopeDetailPage(id: envelope.id),
                      ),
              ),
              InfoRow(
                label: 'Next due',
                value: Fmt.pattern('EEE, d MMM y', bill.nextDue),
              ),
              InfoRow(
                label: 'After that',
                value: Fmt.pattern('EEE, d MMM y', bill.dueAfter(bill.nextDue)),
              ),
              SwitchListTile(
                value: bill.paused,
                onChanged: (v) => bills.update(bill.copyWith(paused: v)),
                title: const Text('Pause this bill'),
              ),
            ],
          ),
          const SectionHeader('Payments'),
          if (payments.isEmpty)
            const Text('No payments recorded yet.')
          else
            ListCard(
              indent: 70,
              children: [
                for (final s in payments.take(12))
                  SpendTile(
                    spend: s,
                    envelopes: context.watchAll<Envelope>(),
                    showDate: true,
                  ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: bill.paused
          ? null
          : BottomBar(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        bills.update(bill.advanced());
                        context.toast(
                          'Skipped to ${Fmt.dayMonth(bill.dueAfter(bill.nextDue))}',
                        );
                      },
                      child: const Text('Skip once'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _pay(context, bill),
                      child: const Text('Mark as paid'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
