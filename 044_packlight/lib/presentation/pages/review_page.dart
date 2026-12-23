import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';

/// After the trip: which things were worth carrying?
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.tripId});

  final String tripId;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final Set<String> _used = {
    for (final i
        in context.read<TripCubit>().byId(widget.tripId)?.items ??
            const <PackItem>[])
      if (i.wasUsed ?? true) i.id,
  };

  Future<void> _save() async {
    await context.updateTrip(widget.tripId, (t) => t.reviewed(_used));
    if (!mounted) return;
    context
      ..toast('Saved. Your next list learns from this.')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final wasted = trip.items
        .where((i) => !_used.contains(i.id))
        .fold(0, (sum, i) => sum + i.totalGrams);
    return Scaffold(
      appBar: AppBar(title: const Text('What did you use?')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  wasted == 0
                      ? 'Everything earned its place'
                      : '${context.unit.small(wasted)} carried for nothing',
                  style: context.text.titleSmall,
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(onPressed: _save, child: const Text('Save review')),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Tap what stayed in the bag. Things you never use twice in a row '
            'are left out of future lists.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final category in ItemCategory.values)
            if (trip.items.any((i) => i.category == category)) ...[
              SectionHeader(
                category.label,
                padding: const EdgeInsets.only(top: 20, bottom: 10),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in trip.items.where(
                    (i) => i.category == category,
                  ))
                    FilterChip(
                      avatar: Icon(
                        _used.contains(item.id)
                            ? Icons.check_rounded
                            : Icons.block_rounded,
                        size: 18,
                        color: _used.contains(item.id)
                            ? context.colors.onPrimary
                            : context.colors.error,
                      ),
                      label: Text(
                        item.name,
                        style: TextStyle(
                          color: _used.contains(item.id)
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: _used.contains(item.id),
                      onSelected: (on) => setState(
                        () => on ? _used.add(item.id) : _used.remove(item.id),
                      ),
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}
