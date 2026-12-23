import 'package:fuelmate/core/core.dart';

import '../../domain/service.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/service_label.dart';
import 'record_form_page.dart';
import 'task_form_page.dart';

class RecordPage extends StatelessWidget {
  const RecordPage({super.key, required this.recordId});

  final String recordId;

  @override
  Widget build(BuildContext context) {
    final record = context.select(
      (CollectionCubit<ServiceRecord> c) =>
          c.state.items.where((r) => r.id == recordId).firstOrNull,
    );
    if (record == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.build_outlined,
          title: 'This visit was deleted',
        ),
      );
    }
    final prefs = context.prefs;
    final task = context.select(
      (CollectionCubit<ServiceTask> c) =>
          c.state.items.where((t) => t.id == record.taskId).firstOrNull,
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit visit',
            onPressed: () => context.push<void>(
              RecordFormPage(vehicleId: record.vehicleId, record: record),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete visit',
            onPressed: () => context
              ..removeWithUndo<ServiceRecord>(record, 'Visit deleted')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Text(record.title, style: context.text.headlineMedium),
          Text(
            '${record.workshop}, ${Fmt.date(record.date)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          FactCard(
            children: [
              FactRow('Cost', prefs.money(record.cents)),
              FactRow('Odometer', prefs.units.distance(record.odometer)),
              if (record.notes.isNotEmpty) FactRow('Notes', record.notes),
            ],
          ),
          if (task != null) ...[
            const SectionHeader('Reminder'),
            AppCard(
              onTap: () => context.push<void>(
                TaskFormPage(vehicleId: task.vehicleId, task: task),
              ),
              child: Row(
                children: [
                  const Icon(Icons.update_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.title, style: context.text.titleMedium),
                        Text(intervalLabel(task, prefs.units)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
