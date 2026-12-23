import 'package:solemate/core/core.dart';

import '../../domain/bookmark.dart';
import '../../domain/sneaker.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.shoe});

  final Sneaker shoe;

  Future<void> _toggle(BuildContext context) async {
    final saved = context.read<CollectionCubit<SavedItem>>();
    final current = saved.byId(shoe.id);
    if (current == null) {
      await saved.add(SavedItem(shoe.id, priceWhenSaved: shoe.price));
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    if (!await saved.remove(shoe.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${shoe.name} removed from saved'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => saved.add(current),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isSaved =
        context.watch<CollectionCubit<SavedItem>>().byId(shoe.id) != null;
    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save',
      onPressed: () => _toggle(context),
      icon: Icon(
        isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isSaved ? context.colors.primary : null,
      ),
    );
  }
}
