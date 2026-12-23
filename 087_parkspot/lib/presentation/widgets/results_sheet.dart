import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import 'lot_card.dart';

enum LotFilter {
  saved('Saved'),
  open('Open now'),
  charging('EV charging'),
  covered('Covered'),
  accessible('Step-free'),
  cheap(r'Under $3/h');

  const LotFilter(this.label);

  final String label;
}

enum LotSort {
  distance('Nearest'),
  price('Cheapest'),
  free('Most space'),
  rating('Best rated');

  const LotSort(this.label);

  final String label;
}

/// Draggable list of car parks below the map.
class ResultsSheet extends StatelessWidget {
  const ResultsSheet({
    super.key,
    required this.scroll,
    required this.lots,
    required this.ratings,
    required this.filters,
    required this.sort,
    required this.onSort,
    required this.onFilter,
    required this.onClear,
  });

  final ScrollController scroll;
  final List<ParkingLot> lots;
  final Map<String, double> ratings;
  final Set<LotFilter> filters;
  final LotSort sort;
  final ValueChanged<LotSort> onSort;
  final ValueChanged<LotFilter> onFilter;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    elevation: 12,
    shadowColor: const Color(0x66000000),
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    clipBehavior: Clip.antiAlias,
    child: ListView(
      controller: scroll,
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: context.colors.outline.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${lots.length} car ${lots.length == 1 ? 'park' : 'parks'}',
                  style: context.text.titleLarge,
                ),
              ),
              PopupMenuButton<LotSort>(
                tooltip: 'Sort results',
                initialValue: sort,
                onSelected: onSort,
                itemBuilder: (_) => [
                  for (final value in LotSort.values)
                    PopupMenuItem(value: value, child: Text(value.label)),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Text(sort.label, style: context.text.labelLarge),
                      const SizedBox(width: 4),
                      const Icon(Icons.swap_vert_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              for (final filter in LotFilter.values)
                FilterChip(
                  label: Text(
                    filter.label,
                    style: TextStyle(
                      color: filters.contains(filter)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: filters.contains(filter),
                  onSelected: (_) => onFilter(filter),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (lots.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Nothing matches',
            message: 'Try fewer filters or another street.',
            actionLabel: 'Clear filters',
            onAction: onClear,
          ),
        for (final lot in lots)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: LotCard(lot: lot, rating: ratings[lot.id]),
          ),
      ],
    ),
  );
}
