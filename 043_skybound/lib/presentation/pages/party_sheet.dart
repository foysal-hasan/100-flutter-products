import 'package:skybound/core/core.dart';

import '../../domain/draft.dart';
import '../../domain/fares.dart';

class PartySheet extends StatefulWidget {
  const PartySheet(this.query, {super.key});

  final TripQuery query;

  @override
  State<PartySheet> createState() => _PartySheetState();
}

class _PartySheetState extends State<PartySheet> {
  late TripQuery _query = widget.query;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Who is flying?', style: context.text.titleLarge),
      const SizedBox(height: 10),
      for (final (label, hint, value, min, change) in [
        (
          'Adults',
          '12 and older',
          _query.adults,
          1,
          (int v) => _query.copyWith(adults: v),
        ),
        (
          'Children',
          '2 to 11, 75% of the fare',
          _query.children,
          0,
          (int v) => _query.copyWith(children: v),
        ),
        (
          'Infants',
          'Under 2, on a lap, 10% of the fare',
          _query.infants,
          0,
          (int v) => _query.copyWith(infants: v),
        ),
      ])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.text.titleSmall),
                    Text(
                      hint,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              QuantityStepper(
                value: value,
                min: min,
                max: 9,
                onChanged: (v) => setState(() => _query = change(v)),
              ),
            ],
          ),
        ),
      const SectionHeader(
        'Cabin',
        padding: EdgeInsets.only(top: 14, bottom: 10),
      ),
      ChoiceChips<CabinClass>(
        values: CabinClass.values,
        selected: _query.cabin,
        labelOf: (c) => c.label,
        onSelected: (c) => setState(() => _query = _query.copyWith(cabin: c)),
      ),
      const SizedBox(height: 16),
      if (_query.infants > _query.adults || _query.travellers > 9)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            _query.problem ?? '',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.error,
            ),
          ),
        ),
      FilledButton(
        onPressed: _query.infants > _query.adults || _query.travellers > 9
            ? null
            : () => context.pop(_query),
        child: const Text('Done'),
      ),
    ],
  );
}
