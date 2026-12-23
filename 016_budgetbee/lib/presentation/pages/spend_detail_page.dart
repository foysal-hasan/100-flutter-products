import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../../domain/insights.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import 'bill_detail_page.dart';
import 'envelope_detail_page.dart';
import 'payee_detail_page.dart';
import 'spend_edit_page.dart';

class SpendDetailPage extends StatelessWidget {
  const SpendDetailPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, Spend spend) {
    context
      ..pop<void>()
      ..removeWithUndo(spend, '${spend.payee} deleted');
  }

  @override
  Widget build(BuildContext context) {
    final spends = context.watchAll<Spend>();
    final spend = spends.where((s) => s.id == id).firstOrNull;
    if (spend == null) return const GonePage(what: 'Expense');
    final envelopes = context.watchAll<Envelope>();
    final visits = payeeStats(
      spends.where(
        (s) => s.payee.trim().toLowerCase() == spend.payee.trim().toLowerCase(),
      ),
    ).first;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Duplicate',
            onPressed: () => context.push<void>(SpendEditPage(template: spend)),
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'Edit expense',
            onPressed: () => context.push<void>(SpendEditPage(existing: spend)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete expense',
            onPressed: () => _delete(context, spend),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(spend.payee, style: context.text.titleLarge),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              context.money(spend.amount),
              style: context.text.displayMedium,
            ),
          ),
          Text(
            Fmt.pattern('EEEE, d MMMM y', spend.date),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SectionHeader(spend.isSplit ? 'Paid from' : 'Envelope'),
          ListCard(
            indent: 70,
            children: [
              for (final part in spend.splits)
                _SplitRow(
                  split: part,
                  envelope: envelopes
                      .where((e) => e.id == part.envelopeId)
                      .firstOrNull,
                ),
            ],
          ),
          const SectionHeader('Details'),
          ListCard(
            children: [
              SwitchListTile(
                value: spend.cleared,
                onChanged: (v) =>
                    context.store<Spend>().update(spend.copyWith(cleared: v)),
                title: const Text('On my bank statement'),
              ),
              InfoRow(
                label: 'Payee',
                value: visits.spends.length == 1
                    ? 'First visit'
                    : '${visits.spends.length} visits',
                onTap: () =>
                    context.push<void>(PayeeDetailPage(name: spend.payee)),
              ),
              if (spend.billId case final billId?)
                InfoRow(
                  label: 'Created by',
                  value: 'Bill',
                  onTap: () => context.push<void>(BillDetailPage(id: billId)),
                ),
              if (spend.memo.isNotEmpty)
                InfoRow(label: 'Note', value: spend.memo),
            ],
          ),
        ],
      ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow({required this.split, required this.envelope});

  final SpendPart split;
  final Envelope? envelope;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    leading: IconBadge(iconFor(envelope), color: toneOf(context, envelope)),
    title: Text(envelope?.name ?? 'Removed envelope'),
    titleTextStyle: context.text.titleSmall,
    trailing: Text(context.money(split.amount), style: context.text.titleSmall),
    onTap: envelope == null
        ? null
        : () => context.push<void>(EnvelopeDetailPage(id: envelope!.id)),
  );
}
