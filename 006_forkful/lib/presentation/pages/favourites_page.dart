import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/restaurant.dart';
import '../../domain/restaurant_filter.dart';
import '../widgets/restaurant_card.dart';

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  RestaurantSort _sort = RestaurantSort.recommended;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Saved places'),
      actions: [
        PopupMenuButton<RestaurantSort>(
          tooltip: 'Sort',
          icon: const Icon(Icons.swap_vert_rounded),
          initialValue: _sort,
          onSelected: (sort) => setState(() => _sort = sort),
          itemBuilder: (_) => [
            for (final sort in RestaurantSort.values)
              PopupMenuItem(value: sort, child: Text(sort.label)),
          ],
        ),
      ],
    ),
    body: CollectionView<Restaurant>(
      builder: (context, items) {
        final saved = RestaurantFilter(
          sort: _sort,
        ).apply(items.where((r) => r.favourite).toList(), Clock.now());
        if (saved.isEmpty) {
          return EmptyState(
            icon: Icons.favorite_outline_rounded,
            title: 'Nothing saved yet',
            message: 'Tap the heart on a restaurant to keep it here.',
            actionLabel: 'Discover places',
            onAction: () => AppShell.goTo(context, 0),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: saved.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.lg),
          itemBuilder: (_, i) => RestaurantCard(saved[i]),
        );
      },
    ),
  );
}
