import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../cubits/prefs_cubit.dart';
import '../fleet_scope.dart';
import '../widgets/tone.dart';
import 'driver_page.dart';
import 'order_page.dart';
import 'trip_page.dart';
import 'vehicle_page.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  bool _urgentOnly = false;

  void _open(FleetAlert a) {
    context.read<PrefsCubit>().markSeen([a.id]);
    context.push<void>(switch (a.kind) {
      AlertKind.late => TripPage(id: a.targetId),
      AlertKind.approval => OrderPage(id: a.targetId),
      AlertKind.safety => DriverPage(id: a.targetId),
      AlertKind.service ||
      AlertKind.paper ||
      AlertKind.fuel => VehiclePage(id: a.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final all = fleet.alerts;
    final alerts = all.where((a) => !_urgentOnly || a.urgent).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          TextButton(
            onPressed: fleet.unseenAlerts == 0
                ? null
                : () =>
                      context.read<PrefsCubit>().markSeen(all.map((a) => a.id)),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChips<bool>(
              values: const [false, true],
              selected: _urgentOnly,
              labelOf: (u) => u
                  ? 'Urgent ${all.where((a) => a.urgent).length}'
                  : 'All ${all.length}',
              padding: const EdgeInsets.symmetric(horizontal: 16),
              onSelected: (u) => setState(() => _urgentOnly = u),
            ),
          ),
          Expanded(
            child: alerts.isEmpty
                ? const EmptyState(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Nothing to do',
                    message: 'Late trips, services and papers show up here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: alerts.length,
                    separatorBuilder: (_, _) => const Divider(indent: 72),
                    itemBuilder: (context, i) {
                      final a = alerts[i];
                      final color = context.tone(a.kind.color);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.16),
                          child: Icon(a.kind.icon, color: color, size: 20),
                        ),
                        title: Text(a.title, style: context.text.titleSmall),
                        subtitle: Text(a.body),
                        trailing: a.urgent
                            ? Pill('Urgent', color: context.colors.error)
                            : fleet.prefs.seenAlerts.contains(a.id)
                            ? null
                            : Badge(
                                backgroundColor: context.colors.primary,
                                smallSize: 9,
                              ),
                        onTap: () => _open(a),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
