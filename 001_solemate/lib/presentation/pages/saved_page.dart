import 'package:solemate/core/core.dart';

import '../../domain/bookmark.dart';
import '../../domain/sneaker.dart';
import '../widgets/sneaker_card.dart';
import 'catalog_page.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = {
      for (final item in context.watch<CollectionCubit<SavedItem>>().items)
        item.id,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Saved pairs')),
      body: CollectionView<Sneaker>(
        builder: (context, shoes) {
          final results = shoes.where((s) => saved.contains(s.id)).toList();
          if (results.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved yet',
              message:
                  'Tap the heart on a pair and we watch its price for you.',
              actionLabel: 'Browse sneakers',
              onAction: () => context.push<void>(const CatalogPage()),
            );
          }
          return CustomScrollView(slivers: [SneakerGrid(results)]);
        },
      ),
    );
  }
}
