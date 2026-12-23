import 'package:simmer/core/core.dart';

import '../../domain/cookbook.dart';
import '../../domain/recipe.dart';
import '../formatting.dart';
import '../widgets/recipe_sheets.dart';
import '../widgets/recipe_widgets.dart';
import 'cookbook_page.dart';

class CookbooksPage extends StatelessWidget {
  const CookbooksPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Cookbooks'),
      actions: [
        IconButton(
          tooltip: 'New cookbook',
          onPressed: () => context.sheet<void>((_) => const CookbookSheet()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Cookbook>(
      empty: EmptyState(
        icon: Icons.collections_bookmark_outlined,
        title: 'No cookbooks yet',
        message: 'Group recipes by mood, season or guest.',
        actionLabel: 'New cookbook',
        onAction: () => context.sheet<void>((_) => const CookbookSheet()),
      ),
      builder: (context, books) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 216,
          crossAxisSpacing: Gap.md,
          mainAxisSpacing: Gap.md,
        ),
        itemCount: books.length,
        itemBuilder: (context, i) => _BookCover(books[i]),
      ),
    ),
  );
}

class _BookCover extends StatelessWidget {
  const _BookCover(this.book);

  final Cookbook book;

  @override
  Widget build(BuildContext context) {
    final recipes = context
        .watch<CollectionCubit<Recipe>>()
        .items
        .where((r) => book.recipeIds.contains(r.id))
        .take(4)
        .toList();
    return AppCard(
      color: Color(book.color),
      onTap: () => context.push<void>(CookbookPage(id: book.id)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: recipes.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  )
                : Row(
                    spacing: 6,
                    children: [
                      for (final half in [
                        recipes.take(2).toList(),
                        recipes.skip(2).toList(),
                      ])
                        if (half.isNotEmpty)
                          Expanded(
                            child: Column(
                              spacing: 6,
                              children: [
                                for (final r in half)
                                  Expanded(child: RecipeArt(r, radius: 12)),
                              ],
                            ),
                          ),
                    ],
                  ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            book.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium?.copyWith(color: Colors.white),
          ),
          Text(
            countLabel(book.recipeIds.length, 'recipe'),
            style: context.text.bodySmall?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
