import 'package:fuelmate/core/core.dart';

import '../../domain/service.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/log_entry.dart';
import '../widgets/service_label.dart';
import '../widgets/vehicle_scaffold.dart';
import 'record_form_page.dart';
import 'task_form_page.dart';

/// Maintenance reminders and past visits.
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) => VehicleScaffold(
    fab: (vehicle) => FloatingActionButton.extended(
      heroTag: 'task_add',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(TaskFormPage(vehicleId: vehicle.id)),
      icon: const Icon(Icons.add_alert_outlined),
      label: const Text('Reminder'),
    ),
    builder: (context, view) {
      final needsCare = view.services
          .where((s) => s.urgency != ServiceUrgency.fine)
          .length;
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          if (view.services.isEmpty)
            const EmptyState(
              icon: Icons.build_outlined,
              title: 'No reminders yet',
              message: 'Set an interval by distance, time or both.',
            )
          else ...[
            Text(
              needsCare == 0
                  ? 'All up to date'
                  : '$needsCare ${needsCare == 1 ? 'job needs' : 'jobs need'} '
                        'attention',
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: 14),
          ],
          for (final status in view.services)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TaskCard(status: status, pace: view.pace, now: view.now),
            ),
          if (view.records.isNotEmpty) ...[
            const SectionHeader('Past visits'),
            LogCard(
              entries: [for (final r in view.records) LogEntry.record(r)],
              view: view,
            ),
          ],
        ],
      );
    },
  );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.status,
    required this.pace,
    required this.now,
  });

  final ServiceStatus status;
  final double pace;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final task = status.task;
    final units = context.prefs.units;
    final tone = urgencyColor(context, status.urgency);
    final expected = status.expectedOn(now, pace);
    final isOverdue = status.urgency == ServiceUrgency.overdue;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 14),
      onTap: () => context.push<void>(
        TaskFormPage(vehicleId: task.vehicleId, task: task),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: context.text.titleMedium),
                    Text(
                      serviceLabel(status, units),
                      style: context.text.bodyMedium?.copyWith(color: tone),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push<void>(
                  RecordFormPage(vehicleId: task.vehicleId, task: task),
                ),
                child: const Text('Mark done'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          WearBar(wear: status.wear, color: tone),
          const SizedBox(height: 8),
          Text(
            [
              intervalLabel(task, units),
              if (expected != null && !isOverdue)
                'expected ${Fmt.pattern('MMM y', expected)}',
            ].join(', '),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
