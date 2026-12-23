import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

/// Edits a [TrailQuery] in a sheet and returns the new one.
class TrailFilters extends StatefulWidget {
  const TrailFilters({super.key, required this.query});

  final TrailQuery query;

  @override
  State<TrailFilters> createState() => _TrailFiltersState();
}

class _TrailFiltersState extends State<TrailFilters> {
  late TrailQuery _query = widget.query;

  void _toggle(TrailFeature feature) {
    final next = {..._query.features};
    if (!next.remove(feature)) next.add(feature);
    setState(() => _query = _query.copyWith(features: next));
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
                    () => _query = TrailQuery(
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
      ChoiceChips<TrailSort>(
        values: TrailSort.values,
        selected: _query.sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
      ),
      const SizedBox(height: Gap.lg),
      Text('Length', style: context.text.titleSmall),
      const SizedBox(height: Gap.sm),
      ChoiceChips<LengthRange>(
        values: LengthRange.values,
        selected: _query.length,
        labelOf: (l) => l.label,
        onSelected: (l) => setState(() => _query = _query.copyWith(length: l)),
      ),
      const SizedBox(height: Gap.lg),
      Text('Along the way', style: context.text.titleSmall),
      const SizedBox(height: Gap.sm),
      Wrap(
        spacing: 8,
        runSpacing: 2,
        children: [
          for (final f in TrailFeature.values)
            FilterChip(
              avatar: Icon(
                f.icon,
                size: 18,
                color: _query.features.contains(f)
                    ? context.colors.onPrimary
                    : context.colors.primary,
              ),
              label: Text(
                f.label,
                style: TextStyle(
                  color: _query.features.contains(f)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: _query.features.contains(f),
              onSelected: (_) => _toggle(f),
            ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('In season now'),
        value: _query.inSeason,
        onChanged: (v) => setState(() => _query = _query.copyWith(inSeason: v)),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(
        onPressed: () => context.pop(_query),
        child: const Text('Show trails'),
      ),
    ],
  );
}
