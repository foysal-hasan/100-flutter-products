import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../widgets/house_widgets.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = {
      for (final item in context.watch<CollectionCubit<SavedItem>>().items)
        item.id,
    };
    final pieces = context
        .watch<CollectionCubit<Garment>>()
        .items
        .where((p) => saved.contains(p.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved pieces')),
      body: pieces.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'Nothing saved',
              message: 'Bookmark a piece to think about it overnight.',
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisExtent: 290,
                crossAxisSpacing: 14,
                mainAxisSpacing: 22,
              ),
              itemCount: pieces.length,
              itemBuilder: (context, index) => PieceTile(pieces[index]),
            ),
    );
  }
}
