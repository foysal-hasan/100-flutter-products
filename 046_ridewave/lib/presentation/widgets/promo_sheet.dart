import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import 'bits.dart';

/// Picks one of the rider's active promos. Returns null when dismissed.
class PromoSheet extends StatelessWidget {
  const PromoSheet({super.key, this.selected});

  final Promo? selected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final promos = context
        .watch<CollectionCubit<Promo>>()
        .items
        .where((p) => p.isActive(now))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Apply a promo', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        if (promos.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No active promos. Add a code in Wallet.',
              style: context.text.bodyLarge,
            ),
          ),
        for (final p in promos)
          RowTile(
            leading: const IconBadge(Icons.sell_rounded),
            title: '${p.code}, ${p.percentOff}% off',
            subtitle: p.minFareCents > 0
                ? 'Fares from ${cents(p.minFareCents)}, '
                      'up to ${cents(p.capCents)}'
                : 'Up to ${cents(p.capCents)}',
            trailing: Icon(
              p == selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
            ),
            onTap: () => context.pop<({Promo? promo})>((promo: p)),
          ),
        if (selected != null)
          TextButton(
            onPressed: () => context.pop<({Promo? promo})>((promo: null)),
            child: const Text('Remove promo'),
          ),
      ],
    );
  }
}
