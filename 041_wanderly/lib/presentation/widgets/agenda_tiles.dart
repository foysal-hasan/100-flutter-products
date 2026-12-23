import 'package:wanderly/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/planner.dart';
import '../../domain/trip.dart';
import '../pages/activity_page.dart';
import '../pages/booking_page.dart';
import '../travel_context.dart';
import 'kinds.dart';

class DayAgenda extends StatelessWidget {
  const DayAgenda({super.key, required this.trip, required this.day});

  final Trip trip;
  final int day;

  @override
  Widget build(BuildContext context) {
    final entries = agendaOf(trip, context.watchBookings(), day);
    final clashing = trip.clashingIds;
    final cost = trip.agenda(day).fold<double>(0, (sum, a) => sum + a.cost);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Day ${day + 1}, ${Fmt.weekday(trip.dateOf(day))}',
                  style: context.text.titleLarge?.copyWith(fontSize: 19),
                ),
              ),
              if (cost > 0)
                Text(
                  'about ${money(cost, trip.currency)}',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (entries.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  Icons.wb_sunny_outlined,
                  size: 32,
                  color: context.colors.tertiary,
                ),
                const SizedBox(height: 10),
                Text('A free day', style: context.text.titleMedium),
                const SizedBox(height: 2),
                const Text(
                  'Leave it open or add something to look forward to.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        for (final (i, entry) in entries.indexed)
          _TimelineRow(
            minutes: entry.minutes,
            color: entry.activity?.kind.color ?? entry.booking!.kind.color,
            isLast: i == entries.length - 1,
            child: entry.activity == null
                ? _BookingTile(entry.booking!)
                : _ActivityTile(
                    trip: trip,
                    activity: entry.activity!,
                    clashes: clashing.contains(entry.activity!.id),
                  ),
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.minutes,
    required this.color,
    required this.isLast,
    required this.child,
  });

  final int minutes;
  final Color color;
  final bool isLast;
  final Widget child;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 44,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(clockOf(minutes), style: context.text.labelMedium),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 19),
            CircleAvatar(radius: 5, backgroundColor: color),
            Expanded(
              child: isLast
                  ? const SizedBox()
                  : VerticalDivider(
                      width: 12,
                      thickness: 1.5,
                      color: context.colors.outlineVariant,
                    ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: child,
          ),
        ),
      ],
    ),
  );
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.trip,
    required this.activity,
    required this.clashes,
  });

  final Trip trip;
  final Activity activity;
  final bool clashes;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey(activity.id),
    direction: DismissDirection.endToStart,
    onDismissed: (_) => context.removeActivity(trip.id, activity),
    background: Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: Icon(Icons.delete_outline, color: context.colors.error),
    ),
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(
        ActivityPage(tripId: trip.id, activityId: activity.id),
      ),
      child: Row(
        children: [
          Icon(
            activity.done ? Icons.check_circle_rounded : activity.kind.icon,
            color: activity.kind.color,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.title, style: context.text.titleSmall),
                Text(
                  clashes
                      ? 'Overlaps with another plan'
                      : [
                          durationLabel(activity.duration),
                          if (activity.cost > 0)
                            money(activity.cost, trip.currency),
                        ].join(', '),
                  style: context.text.bodySmall?.copyWith(
                    color: clashes
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (activity.note.isNotEmpty)
            Icon(
              Icons.sticky_note_2_outlined,
              size: 18,
              color: context.colors.onSurfaceVariant,
            ),
        ],
      ),
    ),
  );
}

class _BookingTile extends StatelessWidget {
  const _BookingTile(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    color: booking.kind.color.withValues(alpha: 0.10),
    onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
    child: Row(
      children: [
        Icon(booking.kind.icon, color: booking.kind.color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(booking.title, style: context.text.titleSmall),
              Text(
                '${booking.provider}, ${booking.code}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, size: 20),
      ],
    ),
  );
}
