import 'package:tablevine/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/dining_event.dart';
import '../../domain/venue.dart';
import '../widgets/event_card.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  /// Highest price in cents, null for any.
  int? _maxPrice;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Special evenings')),
    body: CollectionView<DiningEvent>(
      builder: (context, events) {
        final now = Clock.now();
        final venues = context.watch<CollectionCubit<Venue>>();
        final visible =
            events
                .where(
                  (e) =>
                      e.at.isAfter(now) &&
                      (_maxPrice == null || e.price <= _maxPrice!),
                )
                .toList()
              ..sort((a, b) => a.at.compareTo(b.at));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          children: [
            Text(
              'One night, one menu, a few seats.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<int?>(
              values: const [null, 6000, 10000, 15000],
              selected: _maxPrice,
              labelOf: (v) => v == null ? 'Any price' : 'Up to \$${v ~/ 100}',
              onSelected: (v) => setState(() => _maxPrice = v),
            ),
            const SizedBox(height: Gap.xl),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.local_bar_outlined,
                title: 'No evenings at this price',
                actionLabel: 'Show all',
                onAction: () => setState(() => _maxPrice = null),
              ),
            for (final e in visible)
              if (venues.byId(e.venueId) case final venue?)
                EventCard(event: e, venue: venue, large: true),
          ],
        );
      },
    ),
  );
}
