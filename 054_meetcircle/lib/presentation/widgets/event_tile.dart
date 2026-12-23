import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../pages/event_page.dart';
import 'cover_art.dart';
import 'lookups.dart';

/// Where the signed-in user stands with an event.
(String, Color) eventStatus(BuildContext context, Meetup event) {
  final (label, color) = _status(context, event);
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return (label, isDark ? Color.lerp(color, Colors.white, 0.4)! : color);
}

(String, Color) _status(BuildContext context, Meetup event) {
  final now = DateTime.now();
  final colors = context.colors;
  if (event.isCancelled) return ('Cancelled', colors.error);
  if (event.isPast(now)) {
    return (
      event.rating == null
          ? 'Past'
          : 'Rated ${event.rating!.toStringAsFixed(1)}',
      colors.onSurfaceVariant,
    );
  }
  if (event.isLive(now)) return ('Happening now', colors.tertiary);
  if (event.isHosting) return ('You host', colors.tertiary);
  return switch (event.mine?.status) {
    RsvpStatus.going => ('Going', colors.tertiary),
    RsvpStatus.maybe => ('Maybe', const Color(0xFFB45309)),
    RsvpStatus.waitlist => (
      'Waitlist, number ${event.waitlistPosition('me')}',
      const Color(0xFFB45309),
    ),
    null when !event.acceptsRsvps(now) => (
      'Answers closed',
      colors.onSurfaceVariant,
    ),
    null when event.isFull => ('Waitlist open', colors.error),
    null => (
      event.spotsLeft == 1 ? '1 spot left' : '${event.spotsLeft} spots left',
      colors.primary,
    ),
  };
}

class EventTile extends StatelessWidget {
  const EventTile(this.event, {super.key, this.showsDistance = true});

  final Meetup event;
  final bool showsDistance;

  @override
  Widget build(BuildContext context) {
    final (status, tone) = eventStatus(context, event);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push<void>(EventPage(id: event.id)),
        child: Row(
          children: [
            SizedBox(
              width: 82,
              height: 92,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CoverArt.of(event, radius: 16),
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        Fmt.dayMonth(event.startsAt),
                        style: context.text.labelSmall?.copyWith(
                          color: const Color(0xFF2B1A10),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${dayLabel(event.startsAt)}, ${Fmt.time(event.startsAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  Text(
                    showsDistance
                        ? '${event.place.name}  ·  '
                              '${context.distanceTo(event.place)}'
                        : event.place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    spacing: 6,
                    children: [
                      Flexible(child: Pill(status, color: tone)),
                      if (event.priceCents > 0)
                        Text(
                          priceLabel(event.priceCents),
                          style: context.text.labelMedium,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
