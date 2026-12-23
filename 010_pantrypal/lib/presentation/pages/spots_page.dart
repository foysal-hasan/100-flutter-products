import 'package:pantrypal/core/core.dart';

import '../../domain/pantry_item.dart';
import '../../domain/storage_spot.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/shelf.dart';
import '../widgets/spot_sheet.dart';

class SpotsPage extends StatelessWidget {
  const SpotsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<CollectionCubit<PantryItem>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Storage places')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.sheet<void>((_) => const SpotSheet()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New place'),
      ),
      body: CollectionView<StorageSpot>(
        builder: (context, spots) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: spots.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (_, i) => _SpotCard(
            spot: spots[i],
            stored: items.where((p) => p.spotId == spots[i].id).toList(),
          ),
        ),
      ),
    );
  }
}

class _SpotCard extends StatelessWidget {
  const _SpotCard({required this.spot, required this.stored});

  final StorageSpot spot;
  final List<PantryItem> stored;

  void _delete(BuildContext context) {
    if (stored.isNotEmpty) {
      context.toast('Move ${countLabel(stored.length, 'product')} out first');
      return;
    }
    context.removeWithUndo<StorageSpot>(spot, spot.name);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      onTap: () => context.sheet<void>((_) => SpotSheet(existing: spot)),
      child: Row(
        spacing: Gap.lg,
        children: [
          Icon(spotIcon(spot.kind), color: context.colors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(spot.name, style: context.text.titleMedium),
                Text(
                  '${countLabel(stored.length, 'product')}, '
                  '${context.money(stored.fold(0, (sum, p) => sum + p.value))}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove ${spot.name}',
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete_outline_rounded, size: 21),
          ),
        ],
      ),
    );
  }
}
