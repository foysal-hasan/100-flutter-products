import 'package:packlight/core/core.dart';

import '../../domain/checks.dart';
import '../../domain/trip.dart';
import '../../domain/weight.dart';
import '../pack_context.dart';
import '../widgets/number_sheet.dart';
import '../widgets/suitcase.dart';
import 'airlines_page.dart';
import '../widgets/move_sheet.dart';

/// One bag: contents, limits, scale reading and ways to make it lighter.
class BagPage extends StatelessWidget {
  const BagPage({super.key, required this.tripId, required this.bagId});

  final String tripId;
  final String bagId;

  Future<void> _editWeight(
    BuildContext context,
    WeightUnit unit, {
    required String title,
    required int? current,
    required Luggage Function(int grams) apply,
  }) async {
    final value = await context.sheet<double>(
      (_) => NumberSheet(
        title: title,
        suffix: unit.symbol,
        initial: current == null
            ? ''
            : unit.fromGrams(current).toStringAsFixed(1),
      ),
    );
    if (value == null || !context.mounted) return;
    await context.updateTrip(
      tripId,
      (t) => t.withBag(apply(unit.toGrams(value))),
    );
  }

  Future<void> _rename(BuildContext context, Luggage bag) async {
    final name = await context.sheet<String>(
      (_) => TextSheet(title: 'Rename bag', initial: bag.name),
    );
    if (name != null && context.mounted) {
      await context.updateTrip(
        tripId,
        (t) => t.withBag(bag.copyWith(name: name)),
      );
    }
  }

  Future<void> _pickAirline(BuildContext context, Luggage bag) async {
    final limits = await context.push<AirlineLimits>(
      AirlinesPage(kind: bag.kind),
    );
    if (limits == null || !context.mounted) return;
    await context.updateTrip(
      tripId,
      (t) => t.withBag(bag.copyWith(limitGrams: limits.limitFor(bag.kind))),
    );
  }

  Future<void> _remove(BuildContext context, Trip trip, Luggage bag) async {
    context
      ..applyFix(trip, trip.withoutBag(bag.id), '${bag.name} removed')
      ..pop<void>();
  }

  Future<void> _move(BuildContext context, Trip trip, PackItem item) async {
    final target = await context.sheet<String>(
      (_) => MoveSheet(trip: trip, item: item),
    );
    if (target == null || !context.mounted) return;
    await context.updateTrip(
      tripId,
      (t) => t.withItem(
        target == MoveSheet.wear
            ? item.copyWith(isWorn: true)
            : item.copyWith(luggageId: target),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    final bag = trip?.bag(bagId);
    if (trip == null || bag == null) return const Scaffold();
    final unit = context.unit;
    final contents = trip.itemsIn(bag.id)
      ..sort((a, b) => b.totalGrams.compareTo(a.totalGrams));
    final isOver = trip.spareOf(bag) < 0;
    final balanced = isOver ? rebalance(trip, bag) : null;
    final toWear = isOver
        ? wearable(trip, bag).take(2).toList()
        : const <PackItem>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(bag.name),
        actions: [
          IconButton(
            tooltip: 'Rename bag',
            onPressed: () => _rename(context, bag),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (trip.luggage.length > 1)
            IconButton(
              tooltip: 'Remove bag',
              onPressed: () => _remove(context, trip, bag),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            children: [
              SuitcaseXray(trip: trip, bag: bag),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit.large(trip.gramsOf(bag)),
                      style: context.text.headlineLarge,
                    ),
                    Text(bag.kind.label),
                    const SizedBox(height: 14),
                    LoadBar(trip: trip, bag: bag),
                  ],
                ),
              ),
            ],
          ),
          if (isOver) ...[
            const SizedBox(height: 18),
            AppCard(
              color: context.colors.error.withValues(alpha: 0.07),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Text('Too heavy', style: context.text.titleMedium),
                  if (balanced != null)
                    FilledButton(
                      onPressed: () => context.applyFix(
                        trip,
                        balanced,
                        'Moved a few things to your other bags',
                      ),
                      child: const Text('Spread the weight'),
                    )
                  else
                    const Text(
                      'Your other bags have no room for enough of it. Leave '
                      'something at home or wear it.',
                    ),
                  for (final item in toWear)
                    OutlinedButton(
                      onPressed: () => context.updateTrip(
                        tripId,
                        (t) => t.withItem(item.copyWith(isWorn: true)),
                      ),
                      child: Text(
                        'Wear ${item.name.toLowerCase()}, saves '
                        '${unit.small(item.grams)}',
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SectionHeader('Limits'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  title: const Text('Allowance'),
                  trailing: Text(
                    unit.large(bag.limitGrams),
                    style: context.text.titleSmall,
                  ),
                  onTap: () => _editWeight(
                    context,
                    unit,
                    title: 'Allowance',
                    current: bag.limitGrams,
                    apply: (g) => bag.copyWith(limitGrams: g),
                  ),
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Use an airline limit'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickAirline(context, bag),
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Empty weight'),
                  trailing: Text(
                    unit.large(bag.tareGrams),
                    style: context.text.titleSmall,
                  ),
                  onTap: () => _editWeight(
                    context,
                    unit,
                    title: 'Empty weight',
                    current: bag.tareGrams,
                    apply: (g) => bag.copyWith(tareGrams: g),
                  ),
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('On the scale'),
                  subtitle: bag.measuredGrams == null
                      ? const Text('Weigh it once it is closed')
                      : Text(_scaleNote(unit, trip, bag)),
                  trailing: Text(
                    bag.measuredGrams == null
                        ? 'Add'
                        : unit.large(bag.measuredGrams!),
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  onTap: () => _editWeight(
                    context,
                    unit,
                    title: 'Scale reading',
                    current: bag.measuredGrams,
                    apply: (g) => bag.copyWith(measuredGrams: g),
                  ),
                ),
              ],
            ),
          ),
          SectionHeader('Inside, ${plural(contents.length, 'item')}'),
          if (contents.isEmpty) const Text('Nothing assigned to this bag yet.'),
          for (final item in contents)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Icon(item.category.icon, color: item.category.color),
              title: Text(item.label),
              trailing: Text(
                unit.small(item.totalGrams),
                style: context.text.titleSmall,
              ),
              onTap: () => _move(context, trip, item),
            ),
        ],
      ),
    );
  }

  static String _scaleNote(WeightUnit unit, Trip trip, Luggage bag) {
    final difference = bag.measuredGrams! - trip.gramsOf(bag);
    if (difference.abs() < 50) return 'Matches the estimate';
    return '${unit.small(difference.abs())} '
        '${difference > 0 ? 'more' : 'less'} than estimated';
  }
}
