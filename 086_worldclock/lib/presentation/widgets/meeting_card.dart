import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/meeting.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/meeting_page.dart';

/// Meeting summary in the user's home time.
class MeetingCard extends StatelessWidget {
  const MeetingCard({super.key, required this.meeting, required this.utc});

  final Meeting meeting;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final anchor = catalogCity(meeting.anchorCityId);
    final next = meeting.nextStart(anchor, utc);
    final start = next ?? meeting.startUtc;
    final local = prefs.home.timeAt(start);
    final isLive = next != null && !next.isAfter(utc);
    final muted = context.colors.onSurfaceVariant;
    return Opacity(
      opacity: next == null ? 0.72 : 1,
      child: AppCard(
        onTap: () => context.push<void>(MeetingPage(meetingId: meeting.id)),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    Fmt.pattern('EEE', local),
                    style: context.text.labelSmall?.copyWith(color: muted),
                  ),
                  Text('${local.day}', style: context.text.titleLarge),
                  Text(
                    Fmt.pattern('MMM', local),
                    style: context.text.labelSmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    meeting.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    '${prefs.clock(local)} to '
                    '${prefs.clock(local.add(meeting.duration))}',
                    style: context.text.bodyMedium,
                  ),
                  Row(
                    children: [
                      if (meeting.repeat != MeetingRepeat.none) ...[
                        Icon(Icons.repeat_rounded, size: 14, color: muted),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          '${meeting.personIds.length + 1} people, '
                          '${anchor.name} time',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color: muted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (next != null)
              Pill(
                isLive ? 'Now' : untilLabel(utc, next),
                color: next.difference(utc) < const Duration(hours: 24)
                    ? context.colors.tertiary
                    : muted,
              ),
          ],
        ),
      ),
    );
  }
}
