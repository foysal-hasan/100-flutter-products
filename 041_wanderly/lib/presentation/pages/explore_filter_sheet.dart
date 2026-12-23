import 'package:wanderly/core/core.dart';

import '../../domain/destination.dart';
import '../travel_context.dart';

class ExploreFilterSheet extends StatefulWidget {
  const ExploreFilterSheet({super.key, required this.filter});

  final DestinationFilter filter;

  @override
  State<ExploreFilterSheet> createState() => _ExploreFilterSheetState();
}

class _ExploreFilterSheetState extends State<ExploreFilterSheet> {
  static const _ceiling = 250.0;

  late int? _month = widget.filter.month;
  late double _max = widget.filter.maxDaily ?? _ceiling;
  late DestinationSort _sort = widget.filter.sort;

  DestinationFilter get _result => DestinationFilter(
    query: widget.filter.query,
    style: widget.filter.style,
    savedOnly: widget.filter.savedOnly,
    month: _month,
    maxDaily: _max >= _ceiling ? null : _max,
    sort: _sort,
  );

  @override
  Widget build(BuildContext context) {
    final count = _result.apply(context.watch<DestinationCubit>().items).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Filter places', style: context.text.titleLarge),
        const SectionHeader('Best in'),
        ChoiceChips<int?>(
          values: [null, for (var m = 1; m <= 12; m++) m],
          selected: _month,
          labelOf: (m) =>
              m == null ? 'Any month' : Fmt.pattern('MMM', DateTime(2026, m)),
          onSelected: (m) => setState(() => _month = m),
        ),
        SectionHeader(
          _max >= _ceiling
              ? 'Any daily cost'
              : 'Up to ${money(_max, 'USD')} a day',
        ),
        Slider(
          value: _max,
          min: 50,
          max: _ceiling,
          divisions: 8,
          label: money(_max, 'USD'),
          onChanged: (v) => setState(() => _max = v),
        ),
        const SectionHeader('Order'),
        ChoiceChips<DestinationSort>(
          values: DestinationSort.values,
          selected: _sort,
          labelOf: (s) => switch (s) {
            DestinationSort.recommended => 'Our picks',
            DestinationSort.cheapest => 'Cheapest',
            DestinationSort.name => 'A to Z',
          },
          onSelected: (s) => setState(() => _sort = s),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.pop(_result),
          child: Text(count == 1 ? 'Show 1 place' : 'Show $count places'),
        ),
        TextButton(
          onPressed: () => setState(() {
            _month = null;
            _max = _ceiling;
            _sort = DestinationSort.recommended;
          }),
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
