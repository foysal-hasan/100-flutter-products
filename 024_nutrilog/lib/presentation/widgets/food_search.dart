import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/food_form_page.dart';
import '../pages/food_page.dart';
import 'food_badge.dart';
import 'macro_style.dart';
import 'portion_sheet.dart';

/// Searchable food list. With [meal] set it logs the chosen portion on [date];
/// otherwise it opens the food.
class FoodSearch extends StatefulWidget {
  const FoodSearch({super.key, required this.date, this.meal, this.onLogged});

  final DateTime date;
  final Meal? meal;
  final VoidCallback? onLogged;

  @override
  State<FoodSearch> createState() => _FoodSearchState();
}

class _FoodSearchState extends State<FoodSearch> {
  static const _all = 'All';
  static const _often = 'Often';
  static const _favorites = 'Favorites';
  final _search = TextEditingController();
  String _filter = _all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pick(Food food) async {
    if (widget.meal == null) {
      context.push<void>(FoodPage(foodId: food.id));
      return;
    }
    final entry = await context.sheet<FoodEntry>(
      (_) => PortionSheet(food: food, date: widget.date, meal: widget.meal),
    );
    if (entry == null || !mounted) return;
    context.logEntries([
      entry,
    ], '${food.name} added to ${entry.meal.label.toLowerCase()}');
    widget.onLogged?.call();
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = _all;
  });

  List<Food> _visible(List<Food> foods, List<(String, int)> frequent) {
    final query = _search.text.trim().toLowerCase();
    final rank = {for (final (i, f) in frequent.indexed) f.$1: i};
    final result = [
      for (final f in foods)
        if (f.name.toLowerCase().contains(query) &&
            switch (_filter) {
              _all => true,
              _often => rank.containsKey(f.name),
              _favorites => f.favorite,
              _ => f.category == _filter,
            })
          f,
    ];
    if (_filter == _often) {
      result.sort((a, b) => rank[a.name]!.compareTo(rank[b.name]!));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) => CollectionView<Food>(
    empty: const EmptyState(
      icon: Icons.no_food_outlined,
      title: 'No foods yet',
    ),
    builder: (context, foods) {
      final visible = _visible(
        foods,
        context.watchDiary().frequent(DateTime.now()),
      );
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchField(
              controller: _search,
              hint: 'Search foods',
              onChanged: (_) => setState(() {}),
            ),
          ),
          ChoiceChips<String>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            values: [
              _all,
              _often,
              _favorites,
              ...foods.map((f) => f.category).toSet(),
            ],
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
          ),
          const SizedBox(height: Gap.sm),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matches',
                    message: _search.text.trim().isEmpty
                        ? 'Nothing under $_filter yet.'
                        : 'Create it once and it is here for good.',
                    actionLabel: _search.text.trim().isEmpty
                        ? 'Clear filters'
                        : 'Create "${_search.text.trim()}"',
                    onAction: _search.text.trim().isEmpty
                        ? _clear
                        : () => context.push<void>(
                            FoodFormPage(name: _search.text.trim()),
                          ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: visible.length,
                    itemBuilder: (context, i) =>
                        _FoodRow(visible[i], onTap: () => _pick(visible[i])),
                  ),
          ),
        ],
      );
    },
  );
}

class _FoodRow extends StatelessWidget {
  const _FoodRow(this.food, {required this.onTap});

  final Food food;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final macros = food.forGrams(food.servingGrams);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: FoodBadge(food.category),
      title: Text(food.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${food.servingGrams} g · ${macroLine(macros)}'),
      trailing: Text(
        context.energy(macros.calories),
        style: context.text.titleSmall,
      ),
    );
  }
}
