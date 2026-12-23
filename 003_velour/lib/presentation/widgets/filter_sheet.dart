import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/measurements.dart';
import 'house_widgets.dart';

/// Pops with the edited [GarmentFilter].
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final GarmentFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late GarmentFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    final pieces = context.watch<CollectionCubit<Garment>>().items;
    final count = pieces.where(_filter.matches).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Refine', style: context.text.titleLarge)),
            TextButton(
              onPressed: () => setState(
                () => _filter = GarmentFilter(
                  query: _filter.query,
                  cut: _filter.cut,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        const ChapterTitle('Collection'),
        ChoiceChips<String?>(
          values: [
            null,
            ...{for (final piece in pieces) piece.collection},
          ],
          selected: _filter.collection,
          labelOf: (name) => name ?? 'All',
          onSelected: (name) => setState(
            () => _filter = _filter.copyWith(collection: () => name),
          ),
        ),
        const ChapterTitle('Size in stock'),
        ChoiceChips<String?>(
          values: const [null, ...Measurements.sizes],
          selected: _filter.size,
          labelOf: (size) => size ?? 'Any',
          onSelected: (size) =>
              setState(() => _filter = _filter.copyWith(size: () => size)),
        ),
        const ChapterTitle('Sort by'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final sort in GarmentSort.values)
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
          child: Text(count == 0 ? 'No pieces match' : 'Show $count pieces'),
        ),
      ],
    );
  }
}
