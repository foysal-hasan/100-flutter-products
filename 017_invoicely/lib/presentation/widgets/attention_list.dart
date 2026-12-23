import 'package:invoicely/core/core.dart';

import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../../domain/money.dart';
import '../../domain/recurring.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../pages/client_detail_page.dart';
import '../pages/estimate_detail_page.dart';
import '../pages/invoice_detail_page.dart';
import 'document_tiles.dart';
import 'kit.dart';

/// Decisions waiting for the user, most valuable first.
class AttentionList extends StatelessWidget {
  const AttentionList({super.key});

  void _generate(BuildContext context, List<RecurringInvoice> ready) {
    final invoices = context.store<Invoice>();
    final schedules = context.store<RecurringInvoice>();
    var created = 0;
    for (final schedule in ready) {
      final result = schedule.generate(
        DateTime.now(),
        firstNumber: context.nextInvoiceNumber(),
        newId: newId,
      );
      result.invoices.forEach(invoices.add);
      schedules.update(result.schedule);
      created += result.invoices.length;
    }
    context.toast(created == 1 ? 'Draft created' : '$created drafts created');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final late =
        context
            .watchInvoices()
            .where((v) => v.status == InvoiceStatus.overdue)
            .toList()
          ..sort((a, b) => b.daysLate.compareTo(a.daysLate));
    final ready = context
        .watchAll<RecurringInvoice>()
        .where((r) => r.isReady(now))
        .toList();
    final estimates = context.watchAll<Estimate>();
    final unbilled = <String, double>{};
    void add(String client, double amount) => unbilled.update(
      client,
      (sum) => roundCents(sum + amount),
      ifAbsent: () => amount,
    );
    for (final t in context.watchAll<TimeEntry>()) {
      if (t.isUnbilled) add(t.clientId, t.amount);
    }
    for (final e in context.watchAll<Expense>()) {
      if (e.isUnbilled) add(e.clientId!, e.amount);
    }
    final work = unbilled.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final error = context.colors.error;
    final green = context.colors.tertiary;
    final rows = <Widget>[
      if (ready.isNotEmpty)
        _AttentionRow(
          icon: Icons.event_repeat_rounded,
          title: ready.length == 1
              ? '${ready.single.title} is ready'
              : '${ready.length} recurring invoices are ready',
          subtitle: ready.length == 1
              ? 'Tap to create the draft'
              : 'Tap to create the drafts',
          onTap: () => _generate(context, ready),
        ),
      for (final view in late.take(3))
        _AttentionRow(
          icon: Icons.schedule_rounded,
          color: error,
          title: context.companyOf(view.invoice.clientId),
          subtitle: '${dueText(view)} · ${context.money(view.balance)}',
          onTap: () =>
              context.push<void>(InvoiceDetailPage(id: view.invoice.id)),
        ),
      for (final e in estimates)
        if (e.statusOn(now) == EstimateStatus.accepted)
          _AttentionRow(
            icon: Icons.thumb_up_alt_outlined,
            color: green,
            title: e.title,
            subtitle: 'Accepted, ready to invoice',
            onTap: () => context.push<void>(EstimateDetailPage(id: e.id)),
          ),
      for (final MapEntry(:key, :value) in work.take(2))
        _AttentionRow(
          icon: Icons.timelapse_rounded,
          title: '${context.money(value)} not billed yet',
          subtitle: 'Work for ${context.companyOf(key)}',
          onTap: () => context.push<void>(ClientDetailPage(id: key)),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Needs you'),
        ListCard(indent: 68, children: rows),
      ],
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
    leading: IconBadge(icon, color: color ?? context.colors.primary, size: 40),
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    titleTextStyle: context.text.titleSmall,
    subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
