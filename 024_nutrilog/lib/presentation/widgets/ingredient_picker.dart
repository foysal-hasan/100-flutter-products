import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import 'food_badge.dart';

/// Searchable food list for recipes. Pops a [Food].
class IngredientPicker extends StatefulWidget {
  const IngredientPicker({super.key, required this.taken});

  /// Food ids already in the recipe.
  final Set<String> taken;

  @override
  State<IngredientPicker> createState() => _IngredientPickerState();
}

class _IngredientPickerState extends State<IngredientPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add ingredient')),
    body: CollectionView<Food>(
      builder: (context, foods) {
        final visible = [
          for (final f in foods)
            if (f.name.toLowerCase().contains(_query.trim().toLowerCase())) f,
        ];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchField(
                hint: 'Search foods',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final taken = widget.taken.contains(visible[i].id);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          enabled: !taken,
                          onTap: () => context.pop(visible[i]),
                          leading: FoodBadge(visible[i].category, size: 40),
                          title: Text(visible[i].name),
                          trailing: Icon(
                            taken
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}
