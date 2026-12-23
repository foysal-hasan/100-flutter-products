import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/cook_entry.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_filter.dart';
import '../formatting.dart';
import '../widgets/recipe_filter_sheet.dart';
import '../widgets/recipe_widgets.dart';
import 'cookbooks_page.dart';
import 'recipe_form_page.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});

  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  static const _all = 'All';

  final _search = TextEditingController();
  RecipeFilter _filter = const RecipeFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<RecipeFilter>(
      (_) => RecipeFilterSheet(filter: _filter),
    );
    if (next != null) setState(() => _filter = next);
  }

  void _clear() {
    _search.clear();
    setState(() => _filter = const RecipeFilter());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Recipes'),
      actions: [
        IconButton(
          tooltip: 'Cookbooks',
          onPressed: () => context.push<void>(const CookbooksPage()),
          icon: const Icon(Icons.collections_bookmark_outlined),
        ),
        IconButton(
          tooltip: 'New recipe',
          onPressed: () => context.push<void>(const RecipeFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Recipe>(
      builder: (context, recipes) {
        final cooked = CookingStats.from(
          context.watch<CollectionCubit<CookEntry>>().items,
          Clock.now(),
        ).timesCooked;
        final results = _filter.apply(recipes, cooked);
        final count = _filter.activeCount;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Title, ingredient or tag',
                    onChanged: (v) =>
                        setState(() => _filter = _filter.copyWith(query: v)),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Filters',
                  constraints: const BoxConstraints.tightFor(
                    width: 50,
                    height: 50,
                  ),
                  onPressed: _openFilters,
                  icon: Badge.count(
                    count: count,
                    isLabelVisible: count > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String>(
              values: const [_all, ...Recipe.categories],
              selected: _filter.category ?? _all,
              onSelected: (v) => setState(
                () => _filter = _filter.copyWith(
                  category: () => v == _all ? null : v,
                ),
              ),
            ),
            SectionHeader(
              countLabel(results.length, 'recipe'),
              actionLabel: _filter == const RecipeFilter() ? null : 'Clear',
              onAction: _clear,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            if (results.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing fits',
                message: 'Try a different ingredient, or write it yourself.',
                actionLabel: 'New recipe',
                onAction: () => context.push<void>(const RecipeFormPage()),
              ),
            for (final r in results) RecipeRow(r),
          ],
        );
      },
    ),
  );
}
