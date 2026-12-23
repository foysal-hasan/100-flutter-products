import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../../domain/reservation.dart';
import '../../domain/ride.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../pages/place_picker_page.dart';
import '../pages/reservation_form_page.dart';
import '../pages/reservation_page.dart';
import 'bits.dart';

/// Search bar, saved shortcuts, the next reservation and recent destinations.
class HomePanel extends StatelessWidget {
  const HomePanel({super.key});

  Future<void> _search(BuildContext context) async {
    final place = await context.push<Place>(
      const PlacePickerPage(title: 'Where to?'),
    );
    if (place != null && context.mounted) _go(context, place);
  }

  void _go(BuildContext context, Place place) => context.planTrip(
    pickup: Place.pickup,
    destination: place,
    type: context.read<SettingsCubit>().state.defaultType,
  );

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final places = context.watch<CollectionCubit<Place>>().items;
    final rides = context.watch<CollectionCubit<Ride>>().items;
    final now = DateTime.now();
    final next =
        (context
                .watch<CollectionCubit<Reservation>>()
                .items
                .where((r) => r.at.isAfter(now))
                .toList()
              ..sort((a, b) => a.at.compareTo(b.at)))
            .firstOrNull;
    final recent = <String, Place>{
      for (final ride in rides)
        if (ride.isCompleted) ride.destination.name: ride.destination,
    }.values.where((p) => places.every((s) => s.name != p.name)).take(4);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      children: [
        Text(
          'Where to, ${user?.name.split(' ').first ?? 'there'}?',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: Gap.md),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Material(
                color: context.colors.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: context.colors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _search(context),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      spacing: 10,
                      children: [
                        const Icon(Icons.search_rounded),
                        Expanded(
                          child: Text(
                            'Search a place or address',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton.filled(
              tooltip: 'Reserve for later',
              style: IconButton.styleFrom(
                fixedSize: const Size.square(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => context.push<void>(const ReservationFormPage()),
              icon: const Icon(Icons.event_rounded),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final place in places)
                ActionChip(
                  avatar: Icon(placeIcon(place.kind), size: 18),
                  label: Text(place.name),
                  onPressed: () => _go(context, place),
                ),
            ],
          ),
        ),
        if (next != null) ...[
          const SizedBox(height: Gap.lg),
          NextReservationCard(item: next),
        ],
        const SectionHeader(
          'Recent',
          padding: EdgeInsets.only(top: 20, bottom: 2),
        ),
        for (final place in recent)
          RowTile(
            leading: const IconBadge(Icons.history_rounded),
            title: place.name,
            subtitle: place.address,
            trailing: Text(
              context.watch<SettingsCubit>().state.distance(
                Place.pickup.distanceTo(place),
              ),
              style: context.text.labelMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            onTap: () => _go(context, place),
          ),
      ],
    );
  }
}

class NextReservationCard extends StatelessWidget {
  const NextReservationCard({super.key, required this.item});

  final Reservation item;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.tertiary.withValues(alpha: 0.12),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    onTap: () => context.push<void>(ReservationPage(id: item.id)),
    child: RowTile(
      leading: IconBadge(rideIcon(item.type)),
      title: item.destination.name,
      subtitle: '${Fmt.weekday(item.at)} at ${Fmt.time(item.at)}',
      trailing: const Icon(Icons.chevron_right_rounded),
    ),
  );
}
