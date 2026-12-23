import 'package:packlight/core/core.dart';

import '../../domain/reminders.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';
import 'checks_page.dart';
import 'pack_mode_page.dart';
import 'review_page.dart';
import 'tasks_page.dart';
import 'trip_page.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  Widget _target(Reminder r) => switch (r.kind) {
    ReminderKind.task => TasksPage(tripId: r.tripId),
    ReminderKind.airport => ChecksPage(tripId: r.tripId),
    ReminderKind.pack ||
    ReminderKind.lastMinute => PackModePage(tripId: r.tripId),
    ReminderKind.goHome => TripPage(tripId: r.tripId),
    ReminderKind.review => ReviewPage(tripId: r.tripId),
  };

  IconData _icon(ReminderKind kind) => switch (kind) {
    ReminderKind.task => Icons.checklist_rounded,
    ReminderKind.airport => Icons.gpp_maybe_outlined,
    ReminderKind.pack => Icons.luggage_rounded,
    ReminderKind.lastMinute => Icons.schedule_rounded,
    ReminderKind.goHome => Icons.home_outlined,
    ReminderKind.review => Icons.rate_review_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final reminders = context.watchReminders();
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: reminders.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing to remember',
              message: 'Tasks, packing and airport checks show up in time.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: reminders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = reminders[i];
                return Dismissible(
                  key: ValueKey(r.id),
                  onDismissed: (_) {
                    final prefs = context.read<PreferencesCubit>()
                      ..dismiss(r.id);
                    context.undoable(
                      'Reminder dismissed',
                      () async => prefs.restore(r.id),
                    );
                  },
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => context.push<void>(_target(r)),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: context.colors.primary.withValues(
                            alpha: 0.12,
                          ),
                          child: Icon(
                            _icon(r.kind),
                            size: 22,
                            color: r.kind == ReminderKind.airport
                                ? context.colors.error
                                : context.colors.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.title, style: context.text.titleSmall),
                              Text(
                                r.body,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
