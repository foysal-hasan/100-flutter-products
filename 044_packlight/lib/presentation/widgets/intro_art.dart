import 'package:packlight/core/core.dart';

import '../../domain/generator.dart';
import '../../domain/trip.dart';
import '../pack_context.dart';
import 'suitcase.dart';

Trip _sample(int limit) {
  final bag = Luggage(
    id: 'bag',
    name: 'Carry-on',
    kind: LuggageKind.carryOn,
    limitGrams: limit,
    tareGrams: 2300,
  );
  return Trip(
    id: 'sample',
    name: 'Sample',
    type: 'City break',
    departs: DateTime(2026),
    nights: 4,
    luggage: [bag],
    items: generateItems(
      const TripPlan(type: 'City break', nights: 4, low: 10, high: 20),
      luggage: [bag],
    ),
  );
}

/// Onboarding: a packed suitcase seen through its shell.
class XrayArtwork extends StatelessWidget {
  const XrayArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    final trip = _sample(8000);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 18,
              children: [
                SuitcaseXray(trip: trip, bag: trip.luggage.first, height: 240),
                Wrap(
                  spacing: 14,
                  children: [
                    for (final c in [
                      ItemCategory.clothing,
                      ItemCategory.toiletries,
                      ItemCategory.tech,
                    ])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          CircleAvatar(radius: 5, backgroundColor: c.color),
                          Text(c.label, style: context.text.labelLarge),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Onboarding: a list that writes itself.
class ListArtwork extends StatelessWidget {
  const ListArtwork({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 270,
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('5 nights, 4 to 16 °C', style: context.text.titleMedium),
                  const SizedBox(height: 10),
                  for (final (i, item) in _sample(
                    8000,
                  ).items.where((i) => i.quantity > 1).take(4).indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            i < 2
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(item.label)),
                          Text(
                            '${item.totalGrams} g',
                            style: context.text.labelLarge,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
