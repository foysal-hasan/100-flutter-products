import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import '../../domain/product.dart';
import '../widgets/plant_shelf.dart';
import '../widgets/save_button.dart';
import 'plant_page.dart';

class WishListPage extends StatelessWidget {
  const WishListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = {
      for (final item in context.watch<CollectionCubit<SavedItem>>().items)
        item.id,
    };
    final plants = context
        .watch<CollectionCubit<Plant>>()
        .items
        .where((p) => saved.contains(p.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Wish list')),
      body: plants.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing on your wish list',
              message: 'Tap the heart next to a plant to keep it here.',
            )
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: Gap.md)),
                ShelfList([
                  for (final plant in plants)
                    ShelfItem(
                      species: plant,
                      title: plant.name,
                      subtitle: plant.stock == 0
                          ? 'Growing, back soon'
                          : '${Fmt.money(plant.price, decimals: 0)}, in stock',
                      onTap: () =>
                          context.push<void>(PlantPage(plantId: plant.id)),
                      trailing: SaveButton(productId: plant.id),
                    ),
                ]),
              ],
            ),
    );
  }
}
