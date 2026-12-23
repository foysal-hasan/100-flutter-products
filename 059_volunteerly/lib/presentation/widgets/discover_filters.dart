import 'package:volunteerly/core/core.dart';

import '../../domain/matching.dart';

/// Filter sheet. Pops with the new filters and sort order.
class DiscoverFilters extends StatefulWidget {
  const DiscoverFilters({super.key, required this.query, required this.sort});

  final OpportunityQuery query;
  final OpportunitySort sort;

  @override
  State<DiscoverFilters> createState() => _DiscoverFiltersState();
}

class _DiscoverFiltersState extends State<DiscoverFilters> {
  late double? _distance = widget.query.maxDistanceKm;
  late bool _weekend = widget.query.weekendOnly;
  late bool _open = widget.query.openOnly;
  late bool _saved = widget.query.savedOnly;
  late OpportunitySort _sort = widget.sort;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Filters', style: context.text.titleLarge)),
          TextButton(
            onPressed: () => context.pop((const OpportunityQuery(), _sort)),
            child: const Text('Reset'),
          ),
        ],
      ),
      const SizedBox(height: Gap.md),
      Text('Sort by', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<OpportunitySort>(
        values: OpportunitySort.values,
        selected: _sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _sort = s),
      ),
      const SizedBox(height: Gap.lg),
      Text('Distance', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<double?>(
        values: const [null, 2, 5, 10],
        selected: _distance,
        labelOf: (km) => km == null ? 'Any' : 'Up to ${km.round()} km',
        onSelected: (km) => setState(() => _distance = km),
      ),
      const SizedBox(height: Gap.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('On a weekend'),
        value: _weekend,
        onChanged: (on) => setState(() => _weekend = on),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Places left'),
        value: _open,
        onChanged: (on) => setState(() => _open = on),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Saved only'),
        value: _saved,
        onChanged: (on) => setState(() => _saved = on),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop((
            OpportunityQuery(
              maxDistanceKm: _distance,
              weekendOnly: _weekend,
              openOnly: _open,
              savedOnly: _saved,
            ),
            _sort,
          )),
          child: const Text('Show activities'),
        ),
      ),
    ],
  );
}
