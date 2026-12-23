import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../actions/ride_actions.dart';
import '../widgets/bits.dart';
import '../widgets/city_map.dart';
import 'place_form_page.dart';

class PlacesPage extends StatelessWidget {
  const PlacesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved places')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_place',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const PlaceFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add place'),
    ),
    body: CollectionView<Place>(
      empty: const EmptyState(
        icon: Icons.bookmark_border,
        title: 'No saved places',
        message: 'Save home, work and favourites for one-tap booking.',
      ),
      builder: (context, places) {
        final sorted = [...places]
          ..sort((a, b) => a.kind.index.compareTo(b.kind.index));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(height: 230, child: CityMap(pins: sorted)),
            ),
            const SizedBox(height: Gap.lg),
            for (final p in sorted)
              RowTile(
                leading: IconBadge(placeIcon(p.kind)),
                title: p.name,
                subtitle: p.address,
                trailing: PopupMenuButton<VoidCallback>(
                  tooltip: 'Manage ${p.name}',
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () =>
                          context.push<void>(PlaceFormPage(existing: p)),
                      child: const Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: () {
                        final cubit = context.read<CollectionCubit<Place>>();
                        cubit.remove(p.id);
                        context.undoToast(
                          '${p.name} removed',
                          () => cubit.add(p),
                        );
                      },
                      child: const Text('Remove'),
                    ),
                  ],
                ),
                onTap: () =>
                    context.planTrip(pickup: Place.pickup, destination: p),
              ),
          ],
        );
      },
    ),
  );
}
