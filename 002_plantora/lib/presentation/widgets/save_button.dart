import 'package:plantora/core/core.dart';

import '../../domain/product.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<CollectionCubit<SavedItem>>();
    final isSaved = saved.byId(productId) != null;
    return IconButton(
      tooltip: isSaved ? 'Remove from wish list' : 'Add to wish list',
      onPressed: () =>
          isSaved ? saved.remove(productId) : saved.add(SavedItem(productId)),
      icon: Icon(
        isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isSaved ? context.colors.tertiary : null,
      ),
    );
  }
}
