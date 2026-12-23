import 'package:solemate/core/core.dart';

import '../../domain/sneaker.dart';
import '../../domain/sneaker_filter.dart';
import '../cubits/preferences_cubit.dart';

/// Pops with the edited [SneakerFilter].
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.shoes});

  final SneakerFilter initial;
  final List<Sneaker> shoes;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late SneakerFilter _filter = widget.initial;

  void _toggleBrand(String brand) {
    final brands = {..._filter.brands};
    if (!brands.remove(brand)) brands.add(brand);
    setState(() => _filter = _filter.copyWith(brands: brands));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sizes = context.sizes;
    final count = widget.shoes.where((s) => _filter.matches(s, now)).length;
    final brands = {for (final shoe in widget.shoes) shoe.brand}.toList()
      ..sort();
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
                () => _filter = SneakerFilter(
                  query: _filter.query,
                  category: _filter.category,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        _Label('Size in stock, ${sizes.label}'),
        ChoiceChips<int?>(
          values: const [null, ...Sneaker.allSizes],
          selected: _filter.size,
          labelOf: (size) => size == null ? 'Any' : sizes.number(size),
          onSelected: (size) =>
              setState(() => _filter = _filter.copyWith(size: () => size)),
        ),
        const _Label('Brand'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final brand in brands)
              FilterChip(
                label: Text(
                  brand,
                  style: TextStyle(
                    color: _filter.brands.contains(brand)
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: _filter.brands.contains(brand),
                onSelected: (_) => _toggleBrand(brand),
              ),
          ],
        ),
        _Label('Up to ${Fmt.money(_filter.maxPrice, decimals: 0)}'),
        Slider(
          value: _filter.maxPrice,
          min: 50,
          max: SneakerFilter.priceCeiling,
          divisions: 20,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(maxPrice: value)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Reduced only'),
          value: _filter.onlyReduced,
          onChanged: (value) =>
              setState(() => _filter = _filter.copyWith(onlyReduced: value)),
        ),
        const _Label('Sort by'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final sort in SneakerSort.values)
              ChoiceChip(
                label: Text(
                  sort.label,
                  style: TextStyle(
                    color: _filter.sort == sort
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: _filter.sort == sort,
                onSelected: (_) =>
                    setState(() => _filter = _filter.copyWith(sort: sort)),
              ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: () => context.pop(_filter),
          child: Text(count == 0 ? 'No pairs match' : 'Show $count pairs'),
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
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(text, style: context.text.titleSmall),
  );
}
