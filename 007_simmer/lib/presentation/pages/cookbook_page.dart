import 'package:simmer/core/core.dart';

import '../../domain/cookbook.dart';
import '../../domain/recipe.dart';
import '../actions.dart';
import '../widgets/recipe_sheets.dart';
import '../widgets/recipe_widgets.dart';

class CookbookPage extends StatelessWidget {
  const CookbookPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Cookbook>>();
    final book = cubit.byId(id);
    if (book == null) return Scaffold(appBar: AppBar());
    final recipes = context
        .watch<CollectionCubit<Recipe>>()
        .items
        .where((r) => book.recipeIds.contains(r.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(book.name),
        actions: [
          IconButton(
            tooltip: 'Edit cookbook',
            onPressed: () =>
                context.sheet<void>((_) => CookbookSheet(existing: book)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete cookbook',
            onPressed: () => context
              ..removeWithUndo<Cookbook>(book, book.name)
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: recipes.isEmpty
          ? const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Empty for now',
              message: 'Open a recipe and choose "Add to cookbook".',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                for (final r in recipes)
                  RecipeRow(
                    r,
                    trailing: IconButton(
                      tooltip: 'Take out ${r.title}',
                      onPressed: () => cubit.update(book.toggle(r.id)),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                  ),
              ],
            ),
    );
  }
}
