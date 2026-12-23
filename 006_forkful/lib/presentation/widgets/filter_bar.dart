import 'package:forkful/core/core.dart';

import '../../domain/restaurant.dart';
import '../../domain/restaurant_filter.dart';
import '../formatting.dart';

/// Quick filters plus a button that opens every option.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.filter, required this.onChanged});

  final RestaurantFilter filter;
  final ValueChanged<RestaurantFilter> onChanged;

  Future<void> _openSheet(BuildContext context) async {
    final next = await context.sheet<RestaurantFilter>(
      (_) => FilterSheet(filter: filter),
    );
    if (next != null) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final count = filter.activeCount;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: Gap.sm,
        children: [
          ActionChip(
            avatar: Icon(
              Icons.tune_rounded,
              size: 18,
              color: context.colors.primary,
            ),
            label: Text(count == 0 ? 'Filters' : 'Filters ($count)'),
            onPressed: () => _openSheet(context),
          ),
          _Toggle(
            label: 'Open now',
            selected: filter.openNow,
            onSelected: (v) => onChanged(filter.copyWith(openNow: v)),
          ),
          _Toggle(
            label: 'Under 25 min',
            selected: filter.maxMinutes == 25,
            onSelected: (v) =>
                onChanged(filter.copyWith(maxMinutes: () => v ? 25 : null)),
          ),
          _Toggle(
            label: 'Top rated',
            selected: filter.sort == RestaurantSort.rating,
            onSelected: (v) => onChanged(
              filter.copyWith(
                sort: v ? RestaurantSort.rating : RestaurantSort.recommended,
              ),
            ),
          ),
          _Toggle(
            label: 'Vegan options',
            selected: filter.diet == Diet.vegan,
            onSelected: (v) =>
                onChanged(filter.copyWith(diet: () => v ? Diet.vegan : null)),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(
        color: selected ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: selected,
    onSelected: onSelected,
  );
}

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.filter});

  final RestaurantFilter filter;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late RestaurantFilter _draft = widget.filter;

  void _set(RestaurantFilter next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text('Sort and filter', style: context.text.headlineSmall),
          ),
          TextButton(
            onPressed: _draft.activeCount == 0
                ? null
                : () => _set(
                    RestaurantFilter(
                      query: _draft.query,
                      cuisine: _draft.cuisine,
                    ),
                  ),
            child: const Text('Reset'),
          ),
        ],
      ),
      const _Label('Sort by'),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final sort in RestaurantSort.values)
            _Toggle(
              label: sort.label,
              selected: _draft.sort == sort,
              onSelected: (_) => _set(_draft.copyWith(sort: sort)),
            ),
        ],
      ),
      const _Label('Price up to'),
      SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          for (var tier = 1; tier <= 3; tier++)
            ButtonSegment(value: tier, label: Text(priceTierLabel(tier))),
        ],
        selected: {_draft.maxPriceTier},
        onSelectionChanged: (v) => _set(_draft.copyWith(maxPriceTier: v.first)),
      ),
      const _Label('Delivery time'),
      Wrap(
        spacing: 8,
        children: [
          for (final minutes in const [null, 20, 25, 35])
            _Toggle(
              label: minutes == null ? 'Any' : 'Under $minutes min',
              selected: _draft.maxMinutes == minutes,
              onSelected: (_) =>
                  _set(_draft.copyWith(maxMinutes: () => minutes)),
            ),
        ],
      ),
      const _Label('Diet'),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final diet in Diet.values)
            _Toggle(
              label: diet.label,
              selected: _draft.diet == diet,
              onSelected: (v) =>
                  _set(_draft.copyWith(diet: () => v ? diet : null)),
            ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Open now only'),
        value: _draft.openNow,
        onChanged: (v) => _set(_draft.copyWith(openNow: v)),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_draft),
          child: const Text('Show results'),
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
