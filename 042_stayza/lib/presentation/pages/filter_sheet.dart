import 'package:stayza/core/core.dart';

import '../../domain/search.dart';
import '../stay_context.dart';

const amenityIcons = {
  'Wifi': Icons.wifi_rounded,
  'Kitchen': Icons.kitchen_rounded,
  'Workspace': Icons.desk_rounded,
  'Pool': Icons.pool_rounded,
  'Parking': Icons.local_parking_rounded,
  'Fireplace': Icons.fireplace_rounded,
  'Sauna': Icons.hot_tub_rounded,
  'Washer': Icons.local_laundry_service_rounded,
};

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final StayFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late StayFilter _filter = widget.initial;

  void _set(StayFilter next) => setState(() => _filter = next);

  void _toggle(String amenity) {
    final next = {..._filter.amenities};
    if (!next.remove(amenity)) next.add(amenity);
    _set(_filter.copyWith(amenities: next));
  }

  @override
  Widget build(BuildContext context) {
    final count = searchStays(
      context.watch<ListingCubit>().items,
      _filter,
      bookings: context.watch<BookingCubit>().items,
      reviews: const [],
    ).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Filters', style: context.text.headlineSmall),
        SectionHeader(
          _filter.maxPrice >= StayFilter.ceiling
              ? 'Any price'
              : 'Up to ${whole(_filter.maxPrice)} per night',
          padding: const EdgeInsets.only(top: 18),
        ),
        Slider(
          value: _filter.maxPrice,
          min: 50,
          max: StayFilter.ceiling,
          divisions: 45,
          onChanged: (v) => _set(_filter.copyWith(maxPrice: v)),
        ),
        const SectionHeader(
          'Sort by',
          padding: EdgeInsets.only(top: 6, bottom: 10),
        ),
        ChoiceChips<StaySort>(
          values: StaySort.values,
          selected: _filter.sort,
          labelOf: (s) => switch (s) {
            StaySort.recommended => 'Our picks',
            StaySort.cheapest => 'Lowest price',
            StaySort.topRated => 'Top rated',
          },
          onSelected: (s) => _set(_filter.copyWith(sort: s)),
        ),
        const SectionHeader(
          'Bedrooms',
          padding: EdgeInsets.only(top: 18, bottom: 10),
        ),
        ChoiceChips<int>(
          values: const [0, 1, 2, 3, 4],
          selected: _filter.bedrooms,
          labelOf: (n) => n == 0 ? 'Any' : '$n+',
          onSelected: (n) => _set(_filter.copyWith(bedrooms: n)),
        ),
        const SectionHeader(
          'Must have',
          padding: EdgeInsets.only(top: 18, bottom: 10),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: name, value: icon) in amenityIcons.entries)
              FilterChip(
                avatar: Icon(
                  icon,
                  size: 18,
                  color: _filter.amenities.contains(name)
                      ? context.colors.onPrimary
                      : context.colors.primary,
                ),
                label: Text(
                  name,
                  style: TextStyle(
                    color: _filter.amenities.contains(name)
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: _filter.amenities.contains(name),
                onSelected: (_) => _toggle(name),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Pets welcome'),
          value: _filter.pets,
          onChanged: (v) => _set(_filter.copyWith(pets: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Easy to cancel'),
          subtitle: const Text('Hides homes with a strict policy'),
          value: _filter.freeCancellation,
          onChanged: (v) => _set(_filter.copyWith(freeCancellation: v)),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => context.pop(_filter),
          child: Text('Show ${plural(count, 'home')}'),
        ),
        TextButton(
          onPressed: () => _set(
            const StayFilter().withSearch(
              query: _filter.query,
              guests: _filter.guests,
              dates: _filter.dates,
            ),
          ),
          child: const Text('Reset filters'),
        ),
      ],
    );
  }
}
