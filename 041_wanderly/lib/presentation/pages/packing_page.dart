import 'package:wanderly/core/core.dart';

import '../../domain/planner.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';

class PackingPage extends StatefulWidget {
  const PackingPage({super.key, required this.tripId});

  final String tripId;

  @override
  State<PackingPage> createState() => _PackingPageState();
}

class _PackingPageState extends State<PackingPage> {
  bool _hidePacked = false;

  Future<void> _add(String name, [String group = 'Extras']) =>
      context.updateTrip(
        widget.tripId,
        (t) => t.copyWith(
          packing: [
            ...t.packing,
            PackingItem(id: newId(), name: name, group: group),
          ],
        ),
      );

  Future<void> _remove(PackingItem item) async {
    final cubit = context.read<TripCubit>();
    context.undoable('${item.name} removed', () async {
      final trip = cubit.byId(widget.tripId);
      if (trip != null) {
        await cubit.update(trip.copyWith(packing: [...trip.packing, item]));
      }
    });
    await context.updateTrip(
      widget.tripId,
      (t) =>
          t.copyWith(packing: t.packing.where((p) => p.id != item.id).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final shown = _hidePacked
        ? trip.packing.where((p) => !p.packed)
        : trip.packing;
    final groups = <String, List<PackingItem>>{};
    for (final item in shown) {
      groups.putIfAbsent(item.group, () => []).add(item);
    }
    final suggestions = packingSuggestions(trip);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Packing'),
        actions: [
          IconButton(
            tooltip: _hidePacked ? 'Show packed items' : 'Hide packed items',
            onPressed: () => setState(() => _hidePacked = !_hidePacked),
            icon: Icon(
              _hidePacked
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Progress(trip),
          const SizedBox(height: 14),
          _AddItemField(onAdd: _add),
          if (shown.isEmpty && trip.packing.isNotEmpty)
            const EmptyState(
              icon: Icons.task_alt_rounded,
              title: 'All packed',
              message: 'Everything on the list is in the bag.',
            ),
          for (final MapEntry(key: group, value: items) in groups.entries) ...[
            SectionHeader(group),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final item in items)
                    CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: item.packed,
                      title: Text(
                        item.name,
                        style: item.packed
                            ? context.text.bodyLarge?.copyWith(
                                color: context.colors.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              )
                            : null,
                      ),
                      onChanged: (_) => context.updateTrip(
                        trip.id,
                        (t) => t.togglePacked(item.id),
                      ),
                      secondary: IconButton(
                        tooltip: 'Remove ${item.name}',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => _remove(item),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (suggestions.isNotEmpty) ...[
            SectionHeader('Suggested for ${trip.days} days'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in suggestions.entries)
                  for (final name in value)
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: Text(name),
                      onPressed: () => _add(name, key),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.trip);

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final left = trip.packing.length - trip.packedCount;
    final wait = trip.daysUntil(DateTime.now());
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            value: trip.packedRatio,
            size: 76,
            thickness: 9,
            child: Text(
              Fmt.percent(trip.packedRatio),
              style: context.text.titleSmall,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  left == 0
                      ? 'Ready to go'
                      : '$left ${left == 1 ? 'item' : 'items'} to go',
                  style: context.text.titleLarge,
                ),
                Text(wait > 0 ? '$wait days until ${trip.title}' : trip.title),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddItemField extends StatefulWidget {
  const _AddItemField({required this.onAdd});

  final ValueChanged<String> onAdd;

  @override
  State<_AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<_AddItemField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    widget.onAdd(name);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    textCapitalization: TextCapitalization.sentences,
    onSubmitted: (_) => _submit(),
    decoration: InputDecoration(
      hintText: 'Add an item',
      suffixIcon: IconButton(
        tooltip: 'Add item',
        onPressed: _submit,
        icon: const Icon(Icons.add_rounded),
      ),
    ),
  );
}
