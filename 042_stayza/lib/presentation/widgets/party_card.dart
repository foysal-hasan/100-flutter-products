import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';

class PartyCard extends StatelessWidget {
  const PartyCard({
    super.key,
    required this.party,
    required this.allowPets,
    required this.onChanged,
  });

  final GuestParty party;
  final bool allowPets;
  final ValueChanged<GuestParty> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: [
        for (final (label, hint, value, min, change) in [
          (
            'Adults',
            'Age 13 or older',
            party.adults,
            1,
            (int v) => party.copyWith(adults: v),
          ),
          (
            'Children',
            'Ages 2 to 12',
            party.children,
            0,
            (int v) => party.copyWith(children: v),
          ),
          (
            'Infants',
            'Under 2, do not count',
            party.infants,
            0,
            (int v) => party.copyWith(infants: v),
          ),
          if (allowPets)
            (
              'Pets',
              'Welcome at this home',
              party.pets,
              0,
              (int v) => party.copyWith(pets: v),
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
                  max: label == 'Pets' ? 2 : 10,
                  onChanged: (v) => onChanged(change(v)),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
