import 'package:calendo/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/event.dart';
import '../calendar_context.dart';
import '../pages/person_page.dart';

const _replyColors = {
  Rsvp.accepted: Color(0xFF10B981),
  Rsvp.maybe: Color(0xFFD97706),
  Rsvp.declined: Color(0xFFDC2626),
};

/// Lets an invited user answer. The reply applies to the whole series.
class ReplyCard extends StatelessWidget {
  const ReplyCard({super.key, required this.series});

  final CalendarEvent series;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${context.contactName(series.organizerId)} invited you',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<Rsvp>(
              showSelectedIcon: false,
              emptySelectionAllowed: true,
              segments: const [
                ButtonSegment(value: Rsvp.accepted, label: Text('Going')),
                ButtonSegment(value: Rsvp.maybe, label: Text('Maybe')),
                ButtonSegment(value: Rsvp.declined, label: Text('Decline')),
              ],
              selected: {if (series.response != Rsvp.pending) series.response},
              onSelectionChanged: (reply) =>
                  context.read<CollectionCubit<CalendarEvent>>().update(
                    series.copyWith(
                      response: reply.isEmpty ? Rsvp.pending : reply.first,
                    ),
                  ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Organiser and guests with their replies.
class GuestSection extends StatelessWidget {
  const GuestSection({super.key, required this.event});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context) {
    final going = event.guests.values.where((r) => r == Rsvp.accepted).length;
    final waiting = event.guests.values.where((r) => r == Rsvp.pending).length;
    final user = context.watch<AccountCubit>().state.user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader('Guests', padding: const EdgeInsets.only(top: 20)),
        if (event.guests.isNotEmpty)
          Text(
            '$going going${waiting > 0 ? ', $waiting awaiting' : ''}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 8),
        if (event.isInvitation)
          _GuestTile(id: event.organizerId, status: 'Organiser')
        else if (user != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(user.name, size: 38),
            title: Text(user.name),
            subtitle: const Text('Organiser'),
          ),
        for (final guest in event.guests.entries)
          _GuestTile(
            id: guest.key,
            status: guest.value.label,
            color: _replyColors[guest.value],
          ),
      ],
    );
  }
}

class _GuestTile extends StatelessWidget {
  const _GuestTile({required this.id, required this.status, this.color});

  final String id;
  final String status;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final contact = context.watch<CollectionCubit<Contact>>().byId(id);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Avatar(contact?.name ?? '?', size: 38),
      title: Text(contact?.name ?? 'Removed contact'),
      subtitle: Text(
        status,
        style: TextStyle(color: color ?? context.colors.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: contact == null
          ? null
          : () => context.push<void>(PersonPage(contactId: id)),
    );
  }
}
