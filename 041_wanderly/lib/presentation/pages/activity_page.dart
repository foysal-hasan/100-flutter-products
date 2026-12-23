import 'package:wanderly/core/core.dart';

import '../../domain/planner.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/info_row.dart';
import '../widgets/kinds.dart';
import 'activity_sheet.dart';
import 'expense_form_page.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({
    super.key,
    required this.tripId,
    required this.activityId,
  });

  final String tripId;
  final String activityId;

  Future<void> _edit(BuildContext context, Trip trip, Activity activity) async {
    final edited = await context.sheet<Activity>(
      (_) => ActivitySheet(trip: trip, activity: activity),
    );
    if (edited != null && context.mounted) {
      await context.updateTrip(tripId, (t) => t.withActivity(edited));
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    final activity = trip?.activities
        .where((a) => a.id == activityId)
        .firstOrNull;
    if (trip == null || activity == null) return const Scaffold();
    final clashes = trip.activities.where(activity.clashesWith).toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit activity',
            onPressed: () => _edit(context, trip, activity),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove activity',
            onPressed: () {
              context.removeActivity(tripId, activity);
              context.pop<void>();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              KindBadge(
                icon: activity.kind.icon,
                color: activity.kind.color,
                size: 60,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title, style: context.text.headlineSmall),
                    Text(
                      trip.title,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          InfoCard(
            rows: [
              InfoRow(
                Icons.event_outlined,
                'Day ${activity.day + 1}',
                Fmt.weekday(trip.dateOf(activity.day)),
              ),
              InfoRow(
                Icons.schedule_rounded,
                'Time',
                '${clockOf(activity.minutes)} to '
                    '${clockOf(activity.endMinutes)}',
              ),
              InfoRow(
                Icons.hourglass_empty_rounded,
                'Length',
                durationLabel(activity.duration),
              ),
              InfoRow(
                Icons.payments_outlined,
                'Estimate',
                activity.cost == 0
                    ? 'Free'
                    : money(activity.cost, trip.currency),
              ),
            ],
          ),
          if (activity.note.isNotEmpty) ...[
            const SectionHeader('Note'),
            Text(activity.note, style: context.text.bodyLarge),
          ],
          if (clashes.isNotEmpty) ...[
            const SectionHeader('Overlaps with'),
            for (final other in clashes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => context.push<void>(
                    ActivityPage(tripId: tripId, activityId: other.id),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: context.colors.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(other.title)),
                      Text(clockOf(other.minutes)),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => context.updateTrip(
              tripId,
              (t) => t.withActivity(activity.copyWith(done: !activity.done)),
            ),
            icon: Icon(
              activity.done ? Icons.undo_rounded : Icons.check_rounded,
            ),
            label: Text(activity.done ? 'Mark as not done' : 'Mark as done'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.push<void>(
              ExpenseFormPage(
                tripId: tripId,
                title: activity.title,
                category: activity.kind,
                amount: activity.cost,
              ),
            ),
            icon: const Icon(Icons.add_card_rounded),
            label: const Text('Log what it cost'),
          ),
        ],
      ),
    );
  }
}
