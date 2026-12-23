import 'package:calendo/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/event.dart';

/// Picks guests, keeping existing replies. Null means dismissed.
Future<Map<String, Rsvp>?> showGuestSheet(
  BuildContext context,
  Map<String, Rsvp> guests,
) => context.sheet<Map<String, Rsvp>>((_) => _GuestSheet(guests: guests));

class _GuestSheet extends StatefulWidget {
  const _GuestSheet({required this.guests});

  final Map<String, Rsvp> guests;

  @override
  State<_GuestSheet> createState() => _GuestSheetState();
}

class _GuestSheetState extends State<_GuestSheet> {
  late final _guests = {...widget.guests};

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<CollectionCubit<Contact>>().state.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Guests', style: context.text.titleLarge),
        const SizedBox(height: 8),
        for (final contact in contacts)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Avatar(contact.name, size: 38),
            title: Text(contact.name),
            subtitle: Text(contact.role),
            value: _guests.containsKey(contact.id),
            onChanged: (on) => setState(() {
              if (on ?? false) {
                _guests[contact.id] = widget.guests[contact.id] ?? Rsvp.pending;
              } else {
                _guests.remove(contact.id);
              }
            }),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => context.pop(_guests),
          child: Text(
            _guests.isEmpty ? 'No guests' : 'Invite ${_guests.length}',
          ),
        ),
      ],
    );
  }
}
