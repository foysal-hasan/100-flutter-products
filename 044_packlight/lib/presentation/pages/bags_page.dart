import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';
import '../widgets/suitcase.dart';
import 'bag_page.dart';

/// All bags of a trip.
class BagsPage extends StatelessWidget {
  const BagsPage({super.key, required this.tripId});

  final String tripId;

  Future<void> _add(BuildContext context) async {
    final kind = await context.sheet<LuggageKind>((_) => const _KindSheet());
    if (kind == null || !context.mounted) return;
    final bag = Luggage(
      id: newId(),
      name: kind.label,
      kind: kind,
      limitGrams: kind.usualLimit,
      tareGrams: kind.usualTare,
    );
    await context.updateTrip(tripId, (t) => t.withBag(bag));
    if (context.mounted) {
      await context.push<void>(BagPage(tripId: tripId, bagId: bag.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    if (trip == null) return const Scaffold();
    final worn = trip.items.where((i) => i.isWorn).toList();
    final total = trip.luggage.fold(0, (sum, l) => sum + trip.gramsOf(l));
    return Scaffold(
      appBar: AppBar(title: const Text('Bags')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addBag',
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add bag'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          Text(context.unit.large(total), style: context.text.displaySmall),
          Text(
            'in ${plural(trip.luggage.length, 'bag')}, empty weight included',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          for (final bag in trip.luggage)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: () =>
                    context.push<void>(BagPage(tripId: trip.id, bagId: bag.id)),
                child: Row(
                  children: [
                    SuitcaseXray(trip: trip, bag: bag, height: 104),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(bag.name, style: context.text.titleMedium),
                          Text(
                            '${bag.kind.label}, '
                            '${plural(trip.itemsIn(bag.id).length, 'item')}',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          LoadBar(trip: trip, bag: bag),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (worn.isNotEmpty) ...[
            const SectionHeader('Worn on the way'),
            AppCard(
              child: Text(
                '${worn.map((i) => i.name).join(', ')}. That keeps '
                '${context.unit.small(worn.fold(0, (sum, i) => sum + i.grams * i.quantity))} '
                'out of your bags.',
                style: context.text.bodyLarge,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KindSheet extends StatelessWidget {
  const _KindSheet();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('What kind of bag?', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final kind in LuggageKind.values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(bagIcon(kind), color: context.colors.primary),
          title: Text(kind.label),
          subtitle: Text(
            'Usually up to ${context.unit.large(kind.usualLimit)}',
          ),
          onTap: () => context.pop(kind),
        ),
    ],
  );
}
