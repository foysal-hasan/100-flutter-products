import 'package:museo/core/core.dart';

import '../../domain/visit.dart';

/// Counters for each visitor type.
class PartyCard extends StatelessWidget {
  const PartyCard({super.key, required this.party, required this.onChanged});

  final Party party;
  final ValueChanged<Party> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    child: Column(
      children: [
        for (final (i, (label, hint, value, change)) in [
          (
            'Adults',
            cents(Party.adultCents),
            party.adults,
            (int v) => onChanged(party.copyWith(adults: v)),
          ),
          (
            'Concessions',
            '${cents(Party.concessionCents)}, students and over 65',
            party.concessions,
            (int v) => onChanged(party.copyWith(concessions: v)),
          ),
          (
            'Children',
            'Under 12, free',
            party.children,
            (int v) => onChanged(party.copyWith(children: v)),
          ),
        ].indexed) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: context.text.titleMedium),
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
                  min: 0,
                  max: Party.maxSize,
                  onChanged: change,
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
