import 'package:flutter/services.dart';
import 'package:ridewave/core/core.dart';

import '../../domain/support.dart';
import '../cubits/trip_cubit.dart';
import '../pages/contacts_page.dart';

/// Chooses who gets the trip details, then copies a ready-to-send message.
class ShareSheet extends StatefulWidget {
  const ShareSheet({super.key});

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  late final Set<String> _chosen = {
    for (final c in context.read<CollectionCubit<TrustedContact>>().items)
      if (c.autoShare) c.id,
  };

  Future<void> _copy() async {
    final trip = context.read<TripCubit>().state;
    final driver = trip.driver;
    if (driver == null) return context.pop<void>();
    await Clipboard.setData(
      ClipboardData(
        text:
            'I am on my way to ${trip.destination!.name} with RideWave. '
            '${driver.name} is driving a ${driver.colour.toLowerCase()} '
            '${driver.vehicle}, plate ${driver.plate}.',
      ),
    );
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast('Trip details copied. Paste them into a message.');
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<CollectionCubit<TrustedContact>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Share this trip', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Includes your destination, driver, vehicle and plate.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.sm),
        for (final c in contacts)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Avatar(c.name, size: 42),
            title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(c.phone),
            value: _chosen.contains(c.id),
            onChanged: (on) =>
                setState(() => on! ? _chosen.add(c.id) : _chosen.remove(c.id)),
          ),
        TextButton(
          onPressed: () => context.push<void>(const ContactsPage()),
          child: const Text('Manage trusted contacts'),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(
          onPressed: _chosen.isEmpty ? null : _copy,
          child: Text(
            _chosen.isEmpty
                ? 'Choose a contact'
                : 'Copy message for ${_chosen.length}',
          ),
        ),
      ],
    );
  }
}
