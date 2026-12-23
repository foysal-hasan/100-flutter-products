import 'package:simmer/core/core.dart';

import '../../domain/recipe.dart';
import '../../domain/recipe_filter.dart';

class RecipeFilterSheet extends StatefulWidget {
  const RecipeFilterSheet({super.key, required this.filter});

  final RecipeFilter filter;

  @override
  State<RecipeFilterSheet> createState() => _RecipeFilterSheetState();
}

class _RecipeFilterSheetState extends State<RecipeFilterSheet> {
  late RecipeFilter _draft = widget.filter;

  void _set(RecipeFilter next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text('Filter recipes', style: context.text.headlineSmall),
          ),
          TextButton(
            onPressed: _draft.activeCount == 0
                ? null
                : () => _set(
                    RecipeFilter(
                      query: _draft.query,
                      category: _draft.category,
                    ),
                  ),
            child: const Text('Reset'),
          ),
        ],
      ),
      const _Label('Time'),
      ChoiceChips<int?>(
        values: const [null, 15, 30, 45, 60],
        selected: _draft.maxMinutes,
        labelOf: (m) => m == null ? 'Any' : 'Up to $m min',
        onSelected: (m) => _set(_draft.copyWith(maxMinutes: () => m)),
      ),
      const _Label('Must be'),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final tag in Recipe.allTags)
            FilterChip(
              label: Text(
                tag,
                style: TextStyle(
                  color: _draft.tags.contains(tag)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: _draft.tags.contains(tag),
              onSelected: (on) => _set(
                _draft.copyWith(
                  tags: on
                      ? {..._draft.tags, tag}
                      : ({..._draft.tags}..remove(tag)),
                ),
              ),
            ),
        ],
      ),
      const _Label('Sort by'),
      ChoiceChips<RecipeSort>(
        values: RecipeSort.values,
        selected: _draft.sort,
        labelOf: (s) => switch (s) {
          RecipeSort.title => 'Name',
          RecipeSort.quickest => 'Quickest',
          RecipeSort.mostCooked => 'Most cooked',
        },
        onSelected: (s) => _set(_draft.copyWith(sort: s)),
      ),
      const SizedBox(height: Gap.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Saved recipes only'),
        value: _draft.savedOnly,
        onChanged: (v) => _set(_draft.copyWith(savedOnly: v)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Written by me'),
        value: _draft.mineOnly,
        onChanged: (v) => _set(_draft.copyWith(mineOnly: v)),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_draft),
          child: const Text('Show recipes'),
        ),
      ),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(text, style: context.text.titleSmall),
  );
}
