import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import '../safety/safety_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/lookups.dart';
import 'member_page.dart';

/// Everyone who answered. Hosts check people in and free seats here.
class AttendeesPage extends StatefulWidget {
  const AttendeesPage({super.key, required this.id});

  final String id;

  @override
  State<AttendeesPage> createState() => _AttendeesPageState();
}

class _AttendeesPageState extends State<AttendeesPage> {
  var _status = RsvpStatus.going;
  var _query = '';

  void _remove(Meetup event, Rsvp rsvp) {
    final cubit = context.read<EventsCubit>();
    cubit.withdraw(event.id, rsvp.memberId);
    showUndo(
      ScaffoldMessenger.of(context),
      '${context.nameOf(rsvp.memberId)} removed',
      // Restores the exact state, including anyone promoted meanwhile.
      () => cubit.update(event),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = context.select((EventsCubit c) => c.byId(widget.id));
    context.watch<MembersCubit>();
    final safety = context.watch<SafetyCubit>();
    if (event == null) return Scaffold(appBar: AppBar());
    final now = DateTime.now();
    final canCheckIn = event.isHosting && event.canCheckIn(now);
    final showsArrivals = canCheckIn || (event.isHosting && event.isPast(now));
    final people = event
        .withStatus(_status)
        .where((r) => !safety.isBlocked(r.memberId))
        .where(
          (r) => context
              .nameOf(r.memberId)
              .toLowerCase()
              .contains(_query.toLowerCase()),
        )
        .toList();
    final going = event.withStatus(RsvpStatus.going);
    final arrived = going
        .where((r) => r.isCheckedIn)
        .fold<int>(0, (sum, r) => sum + r.party);
    return Scaffold(
      appBar: AppBar(title: const Text('Guest list')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (showsArrivals) ...[
            AppCard(
              child: Row(
                children: [
                  ProgressRing(
                    size: 64,
                    thickness: 8,
                    color: context.colors.tertiary,
                    value: event.seatsTaken == 0
                        ? 0
                        : arrived / event.seatsTaken,
                    child: Text('$arrived', style: context.text.titleMedium),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$arrived of ${event.seatsTaken} arrived',
                          style: context.text.titleMedium,
                        ),
                        if (event.priceCents > 0)
                          Text(
                            '${priceLabel(event.priceCents)} per person at '
                            'the door',
                            style: context.text.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ] else if (event.isHosting) ...[
            Text(
              'Check-in opens one hour before the start.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
          ],
          SearchField(
            hint: 'Find a guest',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 14),
          ChoiceChips<RsvpStatus>(
            values: RsvpStatus.values,
            selected: _status,
            labelOf: (s) {
              final count = event.withStatus(s).length;
              return switch (s) {
                RsvpStatus.going => 'Going $count',
                RsvpStatus.maybe => 'Maybe $count',
                RsvpStatus.waitlist => 'Waitlist $count',
              };
            },
            onSelected: (s) => setState(() => _status = s),
          ),
          const SizedBox(height: 8),
          if (people.isEmpty)
            EmptyState(
              icon: Icons.people_outline_rounded,
              title: _query.isEmpty ? 'Nobody here yet' : 'Nobody found',
            ),
          for (final (i, rsvp) in people.indexed)
            _GuestTile(
              event: event,
              rsvp: rsvp,
              position: _status == RsvpStatus.waitlist ? i + 1 : null,
              onCheckIn: canCheckIn
                  ? () => context.read<EventsCubit>().toggleCheckIn(
                      event.id,
                      rsvp.memberId,
                    )
                  : null,
              onRemove:
                  event.isHosting && !event.isPast(now) && rsvp.memberId != me
                  ? () => _remove(event, rsvp)
                  : null,
            ),
        ],
      ),
    );
  }
}

class _GuestTile extends StatelessWidget {
  const _GuestTile({
    required this.event,
    required this.rsvp,
    required this.position,
    required this.onCheckIn,
    required this.onRemove,
  });

  final Meetup event;
  final Rsvp rsvp;
  final int? position;
  final VoidCallback? onCheckIn;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isHost = rsvp.memberId == event.hostId;
    final showsArrival = onCheckIn != null && rsvp.status == RsvpStatus.going;
    final detail = [
      if (isHost) 'Host',
      if (position != null) 'Number $position',
      if (rsvp.guests > 0)
        '+${rsvp.guests} ${rsvp.guests == 1 ? 'guest' : 'guests'}',
      if (!isHost) 'answered ${Fmt.ago(rsvp.at)}',
    ].join('  ·  ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Avatar(context.nameOf(rsvp.memberId)),
      title: Text(rsvp.memberId == me ? 'You' : context.nameOf(rsvp.memberId)),
      subtitle: Text(detail),
      onTap: rsvp.memberId == me
          ? null
          : () => context.push<void>(MemberPage(id: rsvp.memberId)),
      trailing: showsArrival
          ? Checkbox(
              value: rsvp.isCheckedIn,
              semanticLabel: 'Arrived',
              onChanged: (_) => onCheckIn!(),
            )
          : onRemove != null
          ? IconButton(
              tooltip: 'Remove guest',
              onPressed: onRemove,
              icon: const Icon(Icons.person_remove_outlined),
            )
          : rsvp.isCheckedIn
          ? Icon(
              Icons.check_circle_rounded,
              semanticLabel: 'Arrived',
              color: context.colors.tertiary,
            )
          : null,
    );
  }
}
