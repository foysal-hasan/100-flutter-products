import 'package:medimate/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/care.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/med_context.dart';
import 'day_page.dart';
import 'medication_page.dart';
import 'visit_form_page.dart';

/// Alerts that appeared since the inbox was last opened.
int unreadAlerts(BuildContext context) {
  final seen = context.prefs.alertsSeenAt;
  final alerts = context.alerts;
  return seen == null
      ? alerts.length
      : alerts.where((a) => a.at.isAfter(seen)).length;
}

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  @override
  void initState() {
    super.initState();
    final prefs = context.read<PrefsCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) => prefs.markAlertsSeen());
  }

  void _open(CareAlert alert) {
    context.read<PrefsCubit>().selectPerson(alert.personId);
    switch (alert.kind) {
      case AlertKind.late || AlertKind.missed:
        context.push<void>(DayPage(day: alert.at.dateOnly));
      case AlertKind.refill || AlertKind.course:
        context.push<void>(MedicationPage(medicationId: alert.targetId));
      case AlertKind.visit:
        final visit = context.read<CollectionCubit<Visit>>().byId(
          alert.targetId,
        );
        if (visit != null) context.push<void>(VisitFormPage(visit: visit));
    }
  }

  @override
  Widget build(BuildContext context) {
    final alerts = context.alerts;
    final now = DateTime.now();
    final today = alerts.where((a) => a.at.isSameDay(now)).toList();
    final earlier = alerts.where((a) => !a.at.isSameDay(now)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing needs you',
              message: 'Late doses, low stock and visits show up here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                for (final (label, group) in [
                  ('Today', today),
                  ('Earlier this week', earlier),
                ])
                  if (group.isNotEmpty) ...[
                    SectionHeader(
                      label,
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (final (i, alert) in group.indexed) ...[
                            if (i > 0) const Divider(indent: 64),
                            _AlertTile(alert: alert, onTap: () => _open(alert)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
              ],
            ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert, required this.onTap});

  final CareAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (alert.kind) {
      AlertKind.late => (Icons.schedule_rounded, const Color(0xFFD97706)),
      AlertKind.missed => (Icons.help_outline_rounded, context.colors.error),
      AlertKind.refill => (Icons.inventory_2_outlined, context.colors.error),
      AlertKind.course => (Icons.flag_outlined, context.colors.primary),
      AlertKind.visit => (Icons.event_rounded, context.colors.primary),
    };
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(alert.title, style: context.text.titleSmall),
      subtitle: Text(alert.body),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
