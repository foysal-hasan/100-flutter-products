import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import '../pages/attendees_page.dart';
import '../safety/undo_toast.dart';
import 'lookups.dart';

/// Bottom bar with the user's answer and the next sensible action.
class RsvpBar extends StatelessWidget {
  const RsvpBar(this.event, {super.key});

  final Meetup event;

  void _withdraw(BuildContext context) {
    final cubit = context.read<EventsCubit>();
    final answer = event.mine!;
    cubit.withdraw(event.id);
    showUndo(
      ScaffoldMessenger.of(context),
      answer.status == RsvpStatus.waitlist
          ? 'You left the waitlist'
          : 'Your seat is free again',
      () => cubit.answer(
        event.id,
        guests: answer.guests,
        isMaybe: answer.status == RsvpStatus.maybe,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final open = event.acceptsRsvps(DateTime.now());
    final mine = event.mine;
    final (title, detail) = event.isHosting
        ? ('You are hosting', '${event.seatsTaken - 1} people are coming')
        : switch (mine?.status) {
            RsvpStatus.going => (
              'You are going',
              mine!.guests == 0
                  ? 'Just you'
                  : 'You and ${mine.guests} '
                        '${mine.guests == 1 ? 'guest' : 'guests'}',
            ),
            RsvpStatus.maybe => ('You said maybe', 'Maybe holds no seat'),
            RsvpStatus.waitlist => (
              'Number ${event.waitlistPosition(me)} in line',
              'You move up when a seat opens',
            ),
            null when !open => ('Answers are closed', 'Ask the host directly'),
            null when event.isFull => ('Event is full', 'Join the waitlist'),
            null => (
              priceLabel(event.priceCents),
              event.spotsLeft == 1
                  ? '1 spot left'
                  : '${event.spotsLeft} spots left',
            ),
          };
    return Material(
      color: context.colors.surfaceContainerLowest,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (event.isHosting)
                FilledButton(
                  onPressed: () =>
                      context.push<void>(AttendeesPage(id: event.id)),
                  child: const Text('Guest list'),
                )
              else if (mine == null)
                FilledButton(
                  onPressed: open
                      ? () => context.sheet<void>((_) => RsvpSheet(event))
                      : null,
                  child: Text(event.isFull ? 'Join waitlist' : 'Join'),
                )
              else ...[
                TextButton(
                  onPressed: () => _withdraw(context),
                  child: const Text('Leave'),
                ),
                OutlinedButton(
                  onPressed: open
                      ? () => context.sheet<void>((_) => RsvpSheet(event))
                      : null,
                  child: const Text('Change'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chooses an answer and the number of guests.
class RsvpSheet extends StatefulWidget {
  const RsvpSheet(this.event, {super.key});

  final Meetup event;

  @override
  State<RsvpSheet> createState() => _RsvpSheetState();
}

class _RsvpSheetState extends State<RsvpSheet> {
  late int _guests = widget.event.mine?.guests ?? 0;
  late bool _isMaybe = widget.event.mine?.status == RsvpStatus.maybe;

  void _save() {
    context.read<EventsCubit>().answer(
      widget.event.id,
      guests: _isMaybe ? 0 : _guests,
      isMaybe: _isMaybe,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final mine = event.mine;
    final held = mine?.status == RsvpStatus.going ? mine!.party : 0;
    final fits = event.spotsLeft + held >= 1 + _guests;
    final total = event.priceCents * (1 + _guests);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(event.title, style: context.text.titleLarge),
        Text(
          '${dayLabel(event.startsAt)}, ${timeRange(event)}',
          style: context.text.bodyMedium,
        ),
        const SizedBox(height: 18),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Going')),
            ButtonSegment(value: true, label: Text('Maybe')),
          ],
          showSelectedIcon: false,
          selected: {_isMaybe},
          onSelectionChanged: (s) => setState(() => _isMaybe = s.first),
        ),
        const SizedBox(height: 14),
        if (!_isMaybe)
          Row(
            children: [
              Expanded(
                child: Text('Bringing guests', style: context.text.bodyLarge),
              ),
              QuantityStepper(
                value: _guests,
                min: 0,
                max: Rsvp.maxGuests,
                onChanged: (v) => setState(() => _guests = v),
              ),
            ],
          ),
        const SizedBox(height: 12),
        Text(
          _isMaybe
              ? 'The host sees that you are interested. No seat is held.'
              : !fits
              ? 'Not enough seats for ${1 + _guests}. You join the waitlist '
                    'and move up when seats open.'
              : total == 0
              ? 'Free. ${_guests == 0 ? 'One seat' : '${1 + _guests} seats'} '
                    'held for you.'
              : '${priceLabel(total)} for ${1 + _guests}, paid at the door.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _save,
          child: Text(
            _isMaybe
                ? 'Say maybe'
                : fits
                ? 'I am going'
                : 'Join waitlist',
          ),
        ),
      ],
    );
  }
}
