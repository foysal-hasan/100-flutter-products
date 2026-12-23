import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';

/// One thing at a time: pack it, skip it or drop it.
class PackModePage extends StatefulWidget {
  const PackModePage({super.key, required this.tripId});

  final String tripId;

  @override
  State<PackModePage> createState() => _PackModePageState();
}

class _PackModePageState extends State<PackModePage> {
  final _skipped = <String>[];

  /// Unpacked items bag by bag; skipped ones come back at the end.
  List<PackItem> _queue(Trip trip) {
    final open = trip.items.where((i) => !i.isPacked).toList()
      ..sort((a, b) {
        final bags = trip.luggage.map((l) => l.id).toList();
        final byBag = bags
            .indexOf(a.luggageId ?? '')
            .compareTo(bags.indexOf(b.luggageId ?? ''));
        return byBag != 0
            ? byBag
            : a.category.index.compareTo(b.category.index);
      });
    return [
      ...open.where((i) => !_skipped.contains(i.id)),
      for (final id in _skipped) ...open.where((i) => i.id == id),
    ];
  }

  Future<void> _pack(Trip trip, PackItem item) =>
      context.updateTrip(trip.id, (t) => t.toggle(item.id));

  void _skip(PackItem item) => setState(
    () => _skipped
      ..remove(item.id)
      ..add(item.id),
  );

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final queue = _queue(trip);
    return Scaffold(
      backgroundColor: context.colors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: context.colors.onPrimary,
        title: Text(
          '${trip.packedCount} of ${trip.items.length}',
          style: context.text.titleLarge?.copyWith(
            color: context.colors.onPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: trip.progress,
                minHeight: 9,
                color: context.colors.tertiary,
                backgroundColor: context.colors.onPrimary.withValues(
                  alpha: 0.2,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: queue.isEmpty
                    ? _AllPacked(trip)
                    : _ItemCard(trip: trip, item: queue.first),
              ),
              const SizedBox(height: 16),
              if (queue.isNotEmpty)
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.colors.onPrimary,
                          side: BorderSide(
                            color: context.colors.onPrimary.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        onPressed: queue.length == 1
                            ? null
                            : () => _skip(queue.first),
                        child: const Text('Later'),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: context.colors.tertiary,
                          foregroundColor: context.colors.onTertiary,
                        ),
                        onPressed: () => _pack(trip, queue.first),
                        child: const Text('It is in'),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.tertiary,
                      foregroundColor: context.colors.onTertiary,
                    ),
                    onPressed: context.pop,
                    child: const Text('Done'),
                  ),
                ),
              if (queue.isNotEmpty)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.onPrimary,
                  ),
                  onPressed: () => context.removeItem(trip.id, queue.first),
                  child: const Text('Leave it at home'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.trip, required this.item});

  final Trip trip;
  final PackItem item;

  @override
  Widget build(BuildContext context) {
    final bag = trip.bag(item.luggageId);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: SizedBox.expand(
        key: ValueKey(item.id),
        child: AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Pill(item.category.label, color: item.category.color),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CircleAvatar(
                      radius: 74,
                      backgroundColor: item.category.color.withValues(
                        alpha: 0.13,
                      ),
                      child: Icon(
                        item.category.icon,
                        size: 74,
                        color: item.category.color,
                      ),
                    ),
                  ),
                ),
              ),
              Text(item.label, style: context.text.headlineLarge),
              const SizedBox(height: 6),
              Text(
                item.isWorn
                    ? 'Put it aside, you are wearing it'
                    : 'Goes in ${bag?.name ?? 'any bag'}, '
                          '${context.unit.small(item.totalGrams)}',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              if (item.isLastMinute)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Pill(
                    'Needed until you leave',
                    icon: Icons.schedule_rounded,
                    color: Color(0xFFB7791F),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllPacked extends StatelessWidget {
  const _AllPacked(this.trip);

  final Trip trip;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.luggage_rounded,
            size: 110,
            color: context.colors.tertiary,
          ),
          const SizedBox(height: 20),
          Text(
            'Zipped and ready',
            style: context.text.headlineLarge?.copyWith(
              color: context.colors.onPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${context.unit.large(trip.itemGrams)} in '
            '${plural(trip.luggage.length, 'bag')}. Have a good trip.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}
