import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';
import '../cubits/preferences_cubit.dart';

/// Pops with the edited [FurnitureFilter].
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final FurnitureFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  static const _widest = 260;

  late FurnitureFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    final units = context.watch<PreferencesCubit>().state;
    final count = context
        .watch<CollectionCubit<Furniture>>()
        .items
        .where(_filter.matches)
        .length;
    final width = _filter.maxWidthCm;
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
                () => _filter = FurnitureFilter(
                  query: _filter.query,
                  room: _filter.room,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        SectionHeader(
          width == null
              ? 'Any width'
              : 'My space is ${units.length(width)} wide',
        ),
        Slider(
          value: (width ?? _widest).toDouble(),
          min: 40,
          max: _widest.toDouble(),
          divisions: 22,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          onChanged: (value) => setState(
            () => _filter = _filter.copyWith(
              maxWidthCm: () => value >= _widest ? null : value.round(),
            ),
          ),
        ),
        SectionHeader('Up to ${Fmt.money(_filter.maxPrice, decimals: 0)}'),
        Slider(
          value: _filter.maxPrice,
          min: 150,
          max: FurnitureFilter.priceCeiling,
          divisions: 27,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(maxPrice: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('In stock now'),
          value: _filter.onlyInStock,
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(onlyInStock: value)),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final sort in FurnitureSort.values)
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
          child: Text(count == 0 ? 'Nothing fits' : 'Show $count pieces'),
        ),
      ],
    );
  }
}
