import 'package:campnest/core/core.dart';

import '../../domain/search.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';

/// Edits a [SiteQuery] in a sheet and returns the new one.
class SiteFilters extends StatefulWidget {
  const SiteFilters({super.key, required this.query});

  final SiteQuery query;

  @override
  State<SiteFilters> createState() => _SiteFiltersState();
}

class _SiteFiltersState extends State<SiteFilters> {
  late SiteQuery _query = widget.query;

  void _toggle(Amenity amenity) {
    final next = {..._query.amenities};
    if (!next.remove(amenity)) next.add(amenity);
    setState(() => _query = _query.copyWith(amenities: next));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text('Filters', style: context.text.titleLarge)),
          TextButton(
            onPressed: _query.activeFilters == 0
                ? null
                : () => setState(
                    () => _query = SiteQuery(
                      text: _query.text,
                      sort: _query.sort,
                    ),
                  ),
            child: const Text('Clear'),
          ),
        ],
      ),
      const SizedBox(height: Gap.sm),
      Text('Sort by', style: context.text.titleSmall),
      const SizedBox(height: Gap.sm),
      ChoiceChips<SiteSort>(
        values: SiteSort.values,
        selected: _query.sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
      ),
      const SizedBox(height: Gap.lg),
      Text('Where you sleep', style: context.text.titleSmall),
      const SizedBox(height: Gap.sm),
      ChoiceChips<PlotType?>(
        values: const [null, ...PlotType.values],
        selected: _query.type,
        labelOf: (t) => t?.label ?? 'Anything',
        onSelected: (t) =>
            setState(() => _query = _query.copyWith(type: () => t)),
      ),
      const SizedBox(height: Gap.lg),
      Row(
        children: [
          Expanded(
            child: Text('Price a night', style: context.text.titleSmall),
          ),
          Text(
            _query.maxCents >= SiteQuery.topPrice
                ? 'Any'
                : 'Up to ${cents(_query.maxCents)}',
            style: context.text.titleSmall,
          ),
        ],
      ),
      Slider(
        min: 1500,
        max: SiteQuery.topPrice.toDouble(),
        divisions: 25,
        value: _query.maxCents.toDouble(),
        onChanged: (v) =>
            setState(() => _query = _query.copyWith(maxCents: v.round())),
      ),
      Text('Must have', style: context.text.titleSmall),
      const SizedBox(height: Gap.sm),
      Wrap(
        spacing: 8,
        runSpacing: 2,
        children: [
          for (final a in Amenity.values)
            FilterChip(
              avatar: Icon(
                a.icon,
                size: 18,
                color: _query.amenities.contains(a)
                    ? context.colors.onPrimary
                    : context.colors.primary,
              ),
              label: Text(
                a.label,
                style: TextStyle(
                  color: _query.amenities.contains(a)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: _query.amenities.contains(a),
              onSelected: (_) => _toggle(a),
            ),
        ],
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(
        onPressed: () => context.pop(_query),
        child: const Text('Show campsites'),
      ),
    ],
  );
}
