import 'package:tablevine/core/core.dart';

import '../../domain/venue_filter.dart';
import '../formatting.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.filter, required this.cuisines});

  final VenueFilter filter;
  final List<String> cuisines;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late VenueFilter _draft = widget.filter;

  void _set(VenueFilter next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Refine', style: context.text.headlineSmall)),
          TextButton(
            onPressed: _draft.activeCount == 0
                ? null
                : () =>
                      _set(VenueFilter(query: _draft.query, area: _draft.area)),
            child: const Text('Reset'),
          ),
        ],
      ),
      const _Label('Cuisine'),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final cuisine in widget.cuisines)
            FilterChip(
              label: Text(
                cuisine,
                style: TextStyle(
                  color: _draft.cuisines.contains(cuisine)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: _draft.cuisines.contains(cuisine),
              onSelected: (on) => _set(
                _draft.copyWith(
                  cuisines: on
                      ? {..._draft.cuisines, cuisine}
                      : ({..._draft.cuisines}..remove(cuisine)),
                ),
              ),
            ),
        ],
      ),
      const _Label('Price up to'),
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (var level = 1; level <= 4; level++)
              ButtonSegment(value: level, label: Text(priceLabel(level))),
          ],
          selected: {_draft.maxPrice},
          onSelectionChanged: (v) => _set(_draft.copyWith(maxPrice: v.first)),
        ),
      ),
      const _Label('Sort by'),
      ChoiceChips<VenueSort>(
        values: VenueSort.values,
        selected: _draft.sort,
        labelOf: (s) => s.label,
        onSelected: (s) => _set(_draft.copyWith(sort: s)),
      ),
      const SizedBox(height: Gap.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Has outdoor tables'),
        value: _draft.outdoorOnly,
        onChanged: (v) => _set(_draft.copyWith(outdoorOnly: v)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('No late cancellation fee'),
        value: _draft.noDeposit,
        onChanged: (v) => _set(_draft.copyWith(noDeposit: v)),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_draft),
          child: const Text('Show restaurants'),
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
