import 'package:meetcircle/core/core.dart';

import '../../domain/discovery.dart';
import '../../domain/place.dart';
import '../cubits/meet_settings_cubit.dart';
import 'lookups.dart';

/// Edits date, distance, price and order. Pops with the new filter.
class FilterSheet extends StatefulWidget {
  const FilterSheet(this.filter, {super.key});

  final EventFilter filter;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  static const _maxKm = 8.0;

  late var _filter = widget.filter;

  @override
  Widget build(BuildContext context) {
    final isMetric = context.read<MeetSettingsCubit>().state.isMetric;
    final distance = _filter.maxDistance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Filters', style: context.text.titleLarge)),
            TextButton(
              onPressed: () => setState(
                () => _filter = EventFilter(
                  query: _filter.query,
                  category: _filter.category,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text('When', style: context.text.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final when in When.values)
              ChoiceChip(
                label: Text(when.label),
                labelStyle: TextStyle(
                  color: when == _filter.when
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
                selected: when == _filter.when,
                onSelected: (_) =>
                    setState(() => _filter = _filter.copyWith(when: when)),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          distance == null
              ? 'Anywhere in the city'
              : 'Within ${distanceLabel(distance, isMetric: isMetric)} of '
                    '${context.watchHome().label}',
          style: context.text.titleSmall,
        ),
        Slider(
          value: distance ?? _maxKm,
          min: 1,
          max: _maxKm,
          divisions: 14,
          onChanged: (v) => setState(
            () => _filter = _filter.copyWith(
              maxDistance: () => v == _maxKm ? null : v,
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Free events only'),
          value: _filter.onlyFree,
          onChanged: (on) =>
              setState(() => _filter = _filter.copyWith(onlyFree: on)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('With a free spot'),
          value: _filter.onlyOpen,
          onChanged: (on) =>
              setState(() => _filter = _filter.copyWith(onlyOpen: on)),
        ),
        const SizedBox(height: 10),
        Text('Sort by', style: context.text.titleSmall),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<EventSort>(
            showSelectedIcon: false,
            segments: [
              for (final sort in EventSort.values)
                ButtonSegment(
                  value: sort,
                  label: Text(
                    sort == EventSort.popular ? 'Popular' : sort.label,
                  ),
                ),
            ],
            selected: {_filter.sort},
            onSelectionChanged: (s) =>
                setState(() => _filter = _filter.copyWith(sort: s.first)),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(_filter),
            child: const Text('Show events'),
          ),
        ),
      ],
    );
  }
}
