import 'package:simmer/core/core.dart';

import '../../domain/kitchen_match.dart';
import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/recipe_widgets.dart';

/// Finds recipes for the ingredients at hand.
class MatchPage extends StatefulWidget {
  const MatchPage({super.key});

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  static const _fresh = {Aisle.produce, Aisle.protein, Aisle.dairy};

  static const _shortList = 16;

  String _query = '';
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    final have = preferences.onHand;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Use what I have'),
        actions: [
          if (have.isNotEmpty)
            TextButton(
              onPressed: cubit.clearOnHand,
              child: const Text('Clear'),
            ),
        ],
      ),
      body: CollectionView<Recipe>(
        builder: (context, recipes) {
          final q = _query.trim().toLowerCase();
          final names =
              {
                for (final r in recipes)
                  for (final i in r.ingredients)
                    if (!preferences.staples.contains(i.name) &&
                        (q.isEmpty
                            ? _fresh.contains(i.aisle)
                            : i.name.toLowerCase().contains(q)))
                      i.name,
                if (q.isEmpty) ...have,
              }.toList()..sort((a, b) {
                final order =
                    (have.contains(a) ? 0 : 1) - (have.contains(b) ? 0 : 1);
                return order != 0 ? order : a.compareTo(b);
              });
          final matches = matchKitchen(recipes, have, preferences.staples);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              SearchField(
                hint: 'Find an ingredient',
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: Gap.md),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final name in _showAll ? names : names.take(_shortList))
                    FilterChip(
                      label: Text(
                        name,
                        style: TextStyle(
                          color: have.contains(name)
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: have.contains(name),
                      onSelected: (_) => cubit.toggleOnHand(name),
                    ),
                  if (!_showAll && names.length > _shortList)
                    ActionChip(
                      label: Text('Show all ${names.length}'),
                      onPressed: () => setState(() => _showAll = true),
                    ),
                ],
              ),
              if (names.isEmpty)
                Text(
                  'No recipe uses "$_query".',
                  style: context.text.bodyMedium,
                ),
              SectionHeader(
                have.isEmpty
                    ? 'Pick two or three things'
                    : countLabel(matches.length, 'idea'),
              ),
              if (have.isEmpty)
                Text(
                  'Start with whatever needs using up first. Staples from '
                  'your settings are assumed.',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              for (final match in matches)
                RecipeRow(
                  match.recipe,
                  caption: match.isReady
                      ? 'You have everything'
                      : 'Missing ${match.missing.map((i) => i.name.toLowerCase()).join(', ')}',
                  captionColor: match.isReady ? context.colors.tertiary : null,
                  trailing: ProgressRing(
                    size: 40,
                    thickness: 5,
                    value: match.score,
                    color: match.isReady
                        ? context.colors.tertiary
                        : context.colors.primary,
                    child: Text(
                      '${match.recipe.ingredients.length - match.missing.length}',
                      style: context.text.labelSmall,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
