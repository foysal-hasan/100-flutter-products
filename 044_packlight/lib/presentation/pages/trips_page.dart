import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';
import '../widgets/luggage_tag.dart';
import 'reminders_page.dart';
import 'settings_page.dart';
import 'trip_form_page.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = context.watchReminders();
    return Scaffold(
      appBar: AppBar(
        title: const Text('PackLight'),
        actions: [
          IconButton(
            tooltip: 'Reminders',
            onPressed: () => context.push<void>(const RemindersPage()),
            icon: Badge.count(
              count: reminders.length,
              isLabelVisible: reminders.isNotEmpty,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PackSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'newTrip',
        onPressed: () => context.push<void>(const TripFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New trip'),
      ),
      body: CollectionView<Trip>(
        empty: EmptyState(
          icon: Icons.luggage_outlined,
          title: 'No trips yet',
          message: 'Tell us where and how long. The list writes itself.',
          actionLabel: 'Plan a trip',
          onAction: () => context.push<void>(const TripFormPage()),
        ),
        builder: (context, trips) {
          final now = DateTime.now();
          final open =
              trips.where((t) => t.phase(now) != TripPhase.home).toList()
                ..sort((a, b) => a.departs.compareTo(b.departs));
          final past =
              trips.where((t) => t.phase(now) == TripPhase.home).toList()
                ..sort((a, b) => b.departs.compareTo(a.departs));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              if (open.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Nothing planned. Your bags are resting.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final trip in open) LuggageTag(trip),
              if (past.isNotEmpty) const SectionHeader('Unpacked'),
              for (final trip in past) PastTripRow(trip),
            ],
          );
        },
      ),
    );
  }
}
