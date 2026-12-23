import 'package:meetcircle/core/core.dart';

import '../../domain/attendance.dart';
import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import '../cubits/meet_settings_cubit.dart';
import '../pages/circle_page.dart';
import '../pages/event_page.dart';
import '../pages/member_page.dart';
import 'events_view.dart';
import 'lookups.dart';

/// Time, place, host, circle and price, with warnings that matter now.
class EventFacts extends StatelessWidget {
  const EventFacts(this.event, {super.key});

  final Meetup event;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final circle = event.circleId == null
        ? null
        : context.watch<CirclesCubit>().byId(event.circleId!);
    final warns = context.select(
      (MeetSettingsCubit c) => c.state.warnsAboutClashes,
    );
    final clash = !warns || event.isPast(now) || event.isCancelled
        ? null
        : clashes(event, context.watch<EventsCubit>().items, me).firstOrNull;
    return Column(
      children: [
        _Fact(
          icon: Icons.schedule_rounded,
          title: '${dayLabel(event.startsAt)}, ${timeRange(event)}',
          detail: event.changedAt != null && !event.isCancelled
              ? 'Time or place changed ${Fmt.ago(event.changedAt!)}'
              : event.closesHoursBefore > 0 && event.acceptsRsvps(now)
              ? 'Answer by ${Fmt.pattern('EEE HH:mm', event.closesAt)}'
              : null,
        ),
        _Fact(
          icon: Icons.place_outlined,
          title: event.place.name,
          detail:
              '${event.place.address}, ${context.distanceTo(event.place)} away',
        ),
        _Fact(
          icon: Icons.payments_outlined,
          title: priceLabel(event.priceCents),
          detail: event.priceCents == 0
              ? null
              : 'Per person, paid to the host at the door',
        ),
        _Fact(
          icon: Icons.campaign_outlined,
          title:
              'Hosted by ${event.isHosting ? 'you' : context.nameOf(event.hostId)}',
          onTap: event.isHosting
              ? null
              : () => context.push<void>(MemberPage(id: event.hostId)),
        ),
        if (circle != null)
          _Fact(
            icon: Icons.groups_2_outlined,
            title: circle.name,
            detail: circle.isPrivate ? 'Members only' : 'Open circle',
            onTap: () => context.push<void>(CirclePage(id: circle.id)),
          ),
        if (clash != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppCard(
              color: const Color(0xFFB45309).withValues(alpha: 0.12),
              padding: const EdgeInsets.all(14),
              onTap: () => context.push<void>(EventPage(id: clash.id)),
              child: Row(
                spacing: 12,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFB45309),
                  ),
                  Expanded(
                    child: Text(
                      'You are going to ${clash.title} at the same time',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.title,
    this.detail,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 21, color: context.colors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                if (detail != null)
                  Text(
                    detail!,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

/// Avatars, seats and the length of the waitlist.
class SeatSummary extends StatelessWidget {
  const SeatSummary({super.key, required this.event, required this.going});

  final Meetup event;
  final List<Rsvp> going;

  @override
  Widget build(BuildContext context) {
    final waiting = event.withStatus(RsvpStatus.waitlist).length;
    final maybe = event.withStatus(RsvpStatus.maybe).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AvatarStack([for (final r in going) context.nameOf(r.memberId)]),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: context.colors.outlineVariant,
          value: event.capacity == 0 ? 0 : event.seatsTaken / event.capacity,
        ),
        const SizedBox(height: 8),
        Text(
          [
            '${event.seatsTaken} of ${event.capacity} seats taken',
            if (maybe > 0) '$maybe maybe',
            if (waiting > 0) '$waiting waiting',
          ].join('  ·  '),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
