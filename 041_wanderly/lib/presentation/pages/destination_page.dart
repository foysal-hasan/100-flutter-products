import 'package:wanderly/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/destination.dart';
import '../../domain/planner.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../travel_context.dart';
import '../widgets/info_row.dart';
import '../widgets/kinds.dart';
import '../widgets/scene.dart';
import 'activity_sheet.dart';
import 'explore_page.dart';
import 'trip_detail_page.dart';
import 'trip_form_page.dart';

class DestinationPage extends StatelessWidget {
  const DestinationPage({super.key, required this.destinationId});

  final String destinationId;

  /// Adds [place] to a planned trip here, or offers to plan one.
  Future<void> _addPlace(
    BuildContext context,
    Destination destination,
    Place place,
  ) async {
    final now = DateTime.now();
    final trip = context
        .read<TripCubit>()
        .items
        .where((t) => t.destinationId == destination.id && !t.isPast(now))
        .firstOrNull;
    if (trip == null) {
      await context.push<void>(TripFormPage(destination: destination));
      return;
    }
    final bookings = context.read<BookingCubit>().items;
    final dayStart = context.read<PreferencesCubit>().state.dayStart * 60;
    var day = 0;
    int? start;
    for (var i = 0; i < trip.days && start == null; i++) {
      start = nextFreeSlot(
        trip,
        bookings,
        i,
        duration: place.duration,
        dayStart: dayStart,
      );
      if (start != null) day = i;
    }
    final activity = await context.sheet<Activity>(
      (_) => ActivitySheet(
        trip: trip,
        day: day,
        suggestedStart: start,
        place: place,
        placeCost: place.cost * Currencies.rate('USD', trip.currency),
      ),
    );
    if (activity == null || !context.mounted) return;
    await context.updateTrip(trip.id, (t) => t.withActivity(activity));
    if (context.mounted) {
      context.toast('Added to day ${activity.day + 1} of ${trip.title}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final place = context.select((DestinationCubit c) => c.byId(destinationId));
    if (place == null) return const Scaffold();
    final trips = context
        .watch<TripCubit>()
        .items
        .where((t) => t.destinationId == destinationId)
        .toList();
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            onPressed: () =>
                context.push<void>(TripFormPage(destination: place)),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: Text('Plan a trip to ${place.name}'),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            foregroundColor: Colors.white,
            backgroundColor: HSLColor.fromColor(
              Color(place.color),
            ).withLightness(0.24).toColor(),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SaveButton(place),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Scene(
                color: Color(place.color),
                style: place.style,
                seed: place.name.length * 3,
                child: SceneShade(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: context.text.displaySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        place.country,
                        style: context.text.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverList.list(
              children: [
                Text(place.about, style: context.text.titleMedium),
                const SizedBox(height: 16),
                InfoCard(
                  rows: [
                    InfoRow(
                      Icons.payments_outlined,
                      'Typical day',
                      money(place.dailyCost, 'USD'),
                    ),
                    InfoRow(
                      Icons.translate_rounded,
                      'Language',
                      place.language,
                    ),
                    InfoRow(
                      Icons.currency_exchange_rounded,
                      'Currency',
                      place.currency,
                    ),
                  ],
                ),
                const SectionHeader('Best time to go'),
                _MonthStrip(place.bestMonths),
                const SectionHeader('Good to know'),
                Text(place.tip, style: context.text.bodyLarge),
                const SectionHeader('Worth your time'),
                for (final p in place.places)
                  _PlaceRow(
                    place: p,
                    onAdd: () => _addPlace(context, place, p),
                  ),
                if (trips.isNotEmpty) ...[
                  const SectionHeader('Your trips here'),
                  for (final trip in trips)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const KindBadge(
                        icon: Icons.map_outlined,
                        color: Color(0xFF0D9488),
                      ),
                      title: Text(trip.title),
                      subtitle: Text(Fmt.date(trip.start)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          context.push<void>(TripDetailPage(tripId: trip.id)),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthStrip extends StatelessWidget {
  const _MonthStrip(this.best);

  final List<int> best;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      for (var m = 1; m <= 12; m++)
        Expanded(
          child: Semantics(
            label:
                '${Fmt.pattern('MMMM', DateTime(2026, m))}, '
                '${best.contains(m) ? 'recommended' : 'not recommended'}',
            excludeSemantics: true,
            child: Column(
              spacing: 6,
              children: [
                Container(
                  height: best.contains(m) ? 34 : 14,
                  margin: EdgeInsets.only(top: best.contains(m) ? 0 : 20),
                  decoration: BoxDecoration(
                    color: best.contains(m)
                        ? context.colors.tertiary
                        : context.colors.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Text(
                  Fmt.pattern('MMMMM', DateTime(2026, m)),
                  style: context.text.labelMedium,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.onAdd});

  final Place place;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        KindBadge(icon: place.kind.icon, color: place.kind.color, size: 48),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(place.name, style: context.text.titleSmall),
              Text(place.about, style: context.text.bodyMedium),
              Text(
                '${durationLabel(place.duration)}, '
                '${place.cost == 0 ? 'free' : money(place.cost, 'USD')}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Add ${place.name} to a trip',
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
  );
}
