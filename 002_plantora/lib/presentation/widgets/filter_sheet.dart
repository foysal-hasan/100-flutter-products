import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import '../../domain/space.dart';

/// Pops with the edited [PlantFilter].
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final PlantFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late PlantFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    final count = context
        .watch<CollectionCubit<Plant>>()
        .items
        .where(_filter.matches)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Filter and sort', style: context.text.titleLarge),
            ),
            TextButton(
              onPressed: () => setState(
                () => _filter = PlantFilter(
                  query: _filter.query,
                  care: _filter.care,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        const _Label('Light you can offer'),
        ChoiceChips<int?>(
          values: const [null, 1, 2, 3],
          selected: _filter.light,
          labelOf: (light) => light == null ? 'Any' : Space.lightLabels[light]!,
          onSelected: (light) =>
              setState(() => _filter = _filter.copyWith(light: () => light)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Safe for cats and dogs'),
          value: _filter.petSafeOnly,
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(petSafeOnly: value)),
        ),
        _Label('Up to ${Fmt.money(_filter.maxPrice, decimals: 0)}'),
        Slider(
          value: _filter.maxPrice,
          min: 10,
          max: PlantFilter.priceCeiling,
          divisions: 14,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(maxPrice: value)),
        ),
        const _Label('Sort by'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final sort in PlantSort.values)
              ChoiceChip(
                label: Text(
                  sort.label,
                  style: TextStyle(
                    color: sort == _filter.sort
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: sort == _filter.sort,
                onSelected: (_) =>
                    setState(() => _filter = _filter.copyWith(sort: sort)),
              ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: () => context.pop(_filter),
          child: Text(count == 0 ? 'No plants match' : 'Show $count plants'),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 10),
    child: Text(text, style: context.text.titleSmall),
  );
}
