import 'package:bookclub/core/core.dart';

import '../../domain/meeting.dart';
import '../pages/meeting_page.dart';
import '../room_actions.dart';

class MeetingTile extends StatelessWidget {
  const MeetingTile({super.key, required this.meeting, this.clubName});

  final Meeting meeting;
  final String? clubName;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isPast = !meeting.endsAt.isAfter(now);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(MeetingPage(meetingId: meeting.id)),
        child: Row(
          children: [
            DateBlock(meeting.startsAt, isMuted: isPast || meeting.cancelled),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (clubName != null)
                    Text(
                      clubName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  Text(
                    meeting.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      decoration: meeting.cancelled
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meeting.cancelled
                        ? 'Cancelled'
                        : '${Fmt.time(meeting.startsAt)} · ${meeting.place}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: meeting.cancelled
                          ? context.colors.error
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isPast && meeting.going)
              const Icon(Icons.check_rounded, size: 20)
            else if (!isPast && !meeting.cancelled)
              FilterChip(
                label: Text(
                  'Going',
                  style: TextStyle(
                    color: meeting.going
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: meeting.going,
                onSelected: (_) => context.toggleGoing(meeting),
              ),
          ],
        ),
      ),
    );
  }
}

/// Day over month, like a page of a tear-off calendar.
class DateBlock extends StatelessWidget {
  const DateBlock(this.date, {super.key, this.isMuted = false});

  final DateTime date;
  final bool isMuted;

  @override
  Widget build(BuildContext context) => Container(
    width: 50,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: context.colors.outlineVariant),
    ),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          color: isMuted
              ? context.colors.onSurfaceVariant
              : context.colors.primary,
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            Fmt.pattern('MMM', date).toUpperCase(),
            textAlign: TextAlign.center,
            style: context.text.labelSmall?.copyWith(
              color: isMuted
                  ? context.colors.surface
                  : context.colors.onPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text('${date.day}', style: context.text.titleLarge),
        ),
      ],
    ),
  );
}
