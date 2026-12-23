import 'package:helpdesk/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/prefs_cubit.dart';
import '../desk.dart';
import 'ticket_page.dart';
import '../widgets/tone.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final alerts = desk.alerts;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          TextButton(
            onPressed: desk.unseenAlerts == 0
                ? null
                : () => context.read<PrefsCubit>().markSeen(
                    alerts.map((a) => a.id),
                  ),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are up to date',
              message: 'Deadlines, replies and low ratings show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, i) => _AlertRow(
                alerts[i],
                unread: !desk.prefs.seenAlerts.contains(alerts[i].id),
                customer: desk.customerName(alerts[i].ticket.customerId),
              ),
            ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow(this.alert, {required this.unread, required this.customer});

  final DeskAlert alert;
  final bool unread;
  final String customer;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: CircleAvatar(
      backgroundColor: alert.kind.color.withValues(alpha: 0.13),
      child: Icon(
        alert.kind.icon,
        size: 20,
        color: context.tone(alert.kind.color),
      ),
    ),
    title: Text(
      alert.kind.label,
      style: context.text.titleSmall?.copyWith(
        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
      ),
    ),
    subtitle: Text(
      '#${alert.ticket.id} ${alert.ticket.subject}\n$customer · '
      '${Fmt.ago(alert.at)}',
    ),
    isThreeLine: true,
    trailing: unread
        ? Badge(backgroundColor: context.colors.primary, smallSize: 9)
        : null,
    onTap: () {
      context.read<PrefsCubit>().markSeen([alert.id]);
      context.push<void>(TicketPage(id: alert.ticket.id));
    },
  );
}
