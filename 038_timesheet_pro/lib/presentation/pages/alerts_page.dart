import 'package:timesheet_pro/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../widgets/entry_tile.dart';
import '../work_context.dart';
import 'entry_editor_page.dart';
import 'invoice_page.dart';
import 'project_page.dart';

/// Problems worth fixing, computed from entries, budgets and invoices.
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.alerts;
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.verified_outlined,
              title: 'Everything in order',
              message:
                  'Overlaps, budgets, late invoices and open weeks are '
                  'checked here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                ListCard(
                  children: [for (final alert in alerts) _AlertTile(alert)],
                ),
              ],
            ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile(this.alert);

  final WorkAlert alert;

  @override
  Widget build(BuildContext context) {
    const amber = Color(0xFFCA8A04);
    final entry = alert.entry;
    String name(TimeEntry e) => e.note.isNotEmpty
        ? e.note
        : context.find<Project>(e.projectId)?.name ?? 'Entry';
    final (icon, color, title, body, page) = switch (alert.kind) {
      AlertKind.longTimer => (
        Icons.timer_rounded,
        context.colors.error,
        'Timer still running',
        'It started more than 8 hours ago. Stop it or correct the start.',
        null,
      ),
      AlertKind.overdue => (
        Icons.receipt_long_rounded,
        context.colors.error,
        '${alert.invoice!.reference} is overdue',
        '${context.find<Client>(alert.invoice!.clientId)?.name ?? 'Client'} owes '
            '${context.money(alert.invoice!.totalCents)} since '
            '${Fmt.dayMonth(alert.invoice!.due)}',
        InvoicePage(invoiceId: alert.invoice!.id),
      ),
      AlertKind.budget => (
        Icons.donut_large_rounded,
        alert.ratio >= 1 ? context.colors.error : amber,
        '${alert.project!.name} budget',
        '${Fmt.percent(alert.ratio)} of ${alert.project!.budgetHours}h used',
        ProjectPage(projectId: alert.project!.id),
      ),
      AlertKind.overlap => (
        Icons.layers_outlined,
        amber,
        'Overlapping time',
        '${name(entry!)} and ${name(alert.other!)} on '
            '${Fmt.weekday(entry.start)}',
        EntryEditorPage(entry: alert.other),
      ),
      AlertKind.unsubmitted => (
        Icons.send_rounded,
        context.colors.primary,
        'Last week is not submitted',
        'Week of ${Fmt.dayMonth(alert.week!)}. Open the timesheet to hand it in.',
        null,
      ),
      AlertKind.longEntry => (
        Icons.hourglass_bottom_rounded,
        amber,
        'Unusually long entry',
        '${name(entry!)}: ${formatHours(entry.duration)} on '
            '${Fmt.weekday(entry.start)}',
        EntryEditorPage(entry: entry),
      ),
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        foregroundColor: color,
        child: Icon(icon, size: 22),
      ),
      title: Text(title, style: context.text.titleSmall),
      subtitle: Text(body),
      trailing: page == null ? null : const Icon(Icons.chevron_right_rounded),
      onTap: page == null ? null : () => context.push<void>(page),
    );
  }
}
