import 'package:skybound/core/core.dart';

import '../../domain/flight.dart';
import '../flyer_context.dart';

class FlightFilterSheet extends StatefulWidget {
  const FlightFilterSheet({
    super.key,
    required this.filter,
    required this.flights,
  });

  final FlightFilter filter;

  /// Every flight of the route.
  final List<Flight> flights;

  @override
  State<FlightFilterSheet> createState() => _FlightFilterSheetState();
}

class _FlightFilterSheetState extends State<FlightFilterSheet> {
  late FlightFilter _filter = widget.filter;

  void _toggle(String airline) {
    final next = {..._filter.airlines};
    if (!next.remove(airline)) next.add(airline);
    setState(() => _filter = _filter.copyWith(airlines: next));
  }

  @override
  Widget build(BuildContext context) {
    final airlines = {for (final f in widget.flights) f.airline};
    final count = widget.flights.where(_filter.matches).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Filter flights', style: context.text.titleLarge),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Nonstop only'),
          value: _filter.nonstopOnly,
          onChanged: (v) =>
              setState(() => _filter = _filter.copyWith(nonstopOnly: v)),
        ),
        SectionHeader(
          'Leaves between ${clockOf(_filter.departAfter)} and '
          '${_filter.departBefore >= 1440 ? '24:00' : clockOf(_filter.departBefore)}',
          padding: const EdgeInsets.only(top: 10),
        ),
        RangeSlider(
          values: RangeValues(
            _filter.departAfter.toDouble(),
            _filter.departBefore.toDouble(),
          ),
          max: 1440,
          divisions: 24,
          onChanged: (v) => setState(
            () => _filter = _filter.copyWith(
              departAfter: v.start.round(),
              departBefore: v.end.round(),
            ),
          ),
        ),
        const SectionHeader(
          'Airlines',
          padding: EdgeInsets.only(top: 8, bottom: 10),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final airline in airlines)
              FilterChip(
                label: Text(
                  airline,
                  style: TextStyle(
                    color: _filter.airlines.contains(airline)
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: _filter.airlines.contains(airline),
                onSelected: (_) => _toggle(airline),
              ),
          ],
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: count == 0 ? null : () => context.pop(_filter),
          child: Text(
            count == 0 ? 'No flights match' : 'Show ${plural(count, 'flight')}',
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _filter = const FlightFilter()),
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
