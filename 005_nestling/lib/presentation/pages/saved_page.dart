import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';
import '../widgets/home_widgets.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = {
      for (final item in context.watch<CollectionCubit<SavedItem>>().items)
        item.id,
    };
    final pieces = context
        .watch<CollectionCubit<Furniture>>()
        .items
        .where((p) => saved.contains(p.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: pieces.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved',
              message: 'Tap the heart on a piece you want to sleep on.',
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisExtent: 238,
                crossAxisSpacing: 14,
                mainAxisSpacing: 18,
              ),
              itemCount: pieces.length,
              itemBuilder: (context, index) => PieceCard(pieces[index]),
            ),
    );
  }
}
