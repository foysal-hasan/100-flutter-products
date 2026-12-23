import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/record_tile.dart';
import '../widgets/spines.dart';
import 'shelves_page.dart';

/// Records on one shelf; swipe to take one off, or file loose ones.
class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, Crate crate, Shelf shelf) async {
    final records = context.read<CollectionCubit<VinylRecord>>();
    final shelves = context.read<CollectionCubit<Shelf>>();
    final contents = crate.records.where((r) => r.shelfId == id).toList();
    final isSure = await context.confirm(
      title: 'Delete ${shelf.name}?',
      message: contents.isEmpty
          ? null
          : 'Its ${contents.length} records stay in your crate as not filed.',
      action: 'Delete',
    );
    if (!isSure) return;
    for (final record in contents) {
      records.update(record.copyWith(shelfId: () => null));
    }
    shelves.remove(id);
    if (context.mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final shelf = crate.shelf(id);
    if (shelf == null) return Scaffold(appBar: AppBar());
    final cubit = context.read<CollectionCubit<VinylRecord>>();
    final records = crate.records.where((r) => r.shelfId == id).toList()
      ..sort((a, b) => a.artist.compareTo(b.artist));
    final loose = crate.records
        .where((r) => crate.shelf(r.shelfId) == null)
        .toList();
    final isFull = crate.isShelfFull(shelf);
    return Scaffold(
      appBar: AppBar(
        title: Text(shelf.name),
        actions: [
          IconButton(
            tooltip: 'Edit shelf',
            onPressed: () =>
                context.sheet<void>((_) => ShelfForm(shelf: shelf)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete shelf',
            onPressed: () => _delete(context, crate, shelf),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Spines(records: records, height: 130),
          const SizedBox(height: 14),
          Text(
            '${records.length} of ${shelf.capacity} slots, '
            '${context.money(records.fold(0, (s, r) => s + r.valueCents))}',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final record in records)
            Dismissible(
              key: ValueKey(record.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: context.colors.primary,
                child: Text(
                  'Take off',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
              ),
              onDismissed: (_) {
                cubit.update(record.copyWith(shelfId: () => null));
                context.undoable(
                  'Taken off ${shelf.name}',
                  () => cubit.update(record),
                );
              },
              child: RecordTile(record: record),
            ),
          if (loose.isNotEmpty)
            SectionHeader(isFull ? 'Shelf is full' : 'Waiting to be filed'),
          for (final record in loose)
            RecordTile(
              record: record,
              trailing: TextButton(
                onPressed: isFull
                    ? null
                    : () => cubit.update(record.copyWith(shelfId: () => id)),
                child: const Text('File here'),
              ),
            ),
        ],
      ),
    );
  }
}
