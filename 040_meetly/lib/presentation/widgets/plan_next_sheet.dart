import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../../domain/scheduling.dart';
import '../meeting_context.dart';
import '../pages/meeting_page.dart';

/// Creates the follow-up of [meeting] and opens it.
Future<void> showPlanNext(BuildContext context, Meeting meeting) async {
  final cadence = await context.sheet<Cadence>(
    (_) => _PlanNextSheet(meeting: meeting),
  );
  if (cadence == null || !context.mounted) return;
  final next = planNext(
    meeting,
    start: cadence.from(_base(meeting)),
    newId: newId,
  );
  context.meetingsCubit.add(next);
  await context.push<void>(MeetingPage(meetingId: next.id));
}

/// Counts from today for meetings long past, so the next one is not in the
/// past as well.
DateTime _base(Meeting meeting) {
  final now = DateTime.now();
  return meeting.start.isBefore(now)
      ? DateTime(
          now.year,
          now.month,
          now.day,
          meeting.start.hour,
          meeting.start.minute,
        )
      : meeting.start;
}

class _PlanNextSheet extends StatelessWidget {
  const _PlanNextSheet({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final topics = planNext(meeting, start: meeting.start, newId: newId).agenda;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Plan the next one', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          topics.isEmpty
              ? 'Same people and place. Nothing is left over.'
              : 'Same people and place. These topics come along:',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        for (final t in topics)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(
                  Icons.subdirectory_arrow_right_rounded,
                  size: 18,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(t.text)),
              ],
            ),
          ),
        const Divider(height: 24),
        for (final c in Cadence.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_rounded),
            title: Text(c.label),
            subtitle: Text(Fmt.weekday(c.from(_base(meeting)))),
            onTap: () => context.pop(c),
          ),
      ],
    );
  }
}
