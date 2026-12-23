import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/record_tile.dart';
import '../widgets/spines.dart';
import 'shelf_page.dart';

class ShelvesPage extends StatelessWidget {
  const ShelvesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Shelves'),
      actions: [
        IconButton(
          tooltip: 'New shelf',
          onPressed: () => context.sheet<void>((_) => const ShelfForm()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Shelf>(
      empty: EmptyState(
        icon: Icons.shelves,
        title: 'No shelves yet',
        message: 'Add one to know where every record lives.',
        actionLabel: 'New shelf',
        onAction: () => context.sheet<void>((_) => const ShelfForm()),
      ),
      builder: (context, shelves) {
        final crate = context.watchCrate();
        final loose = crate.records
            .where((r) => crate.shelf(r.shelfId) == null)
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            for (final shelf in shelves)
              Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: InkWell(
                  onTap: () => context.push<void>(ShelfPage(id: shelf.id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              shelf.name,
                              style: context.text.titleMedium,
                            ),
                          ),
                          Text(
                            '${crate.onShelf(shelf.id)} of ${shelf.capacity}',
                            style: context.text.labelLarge?.copyWith(
                              color: crate.isShelfFull(shelf)
                                  ? context.colors.error
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Spines(
                        records: crate.records
                            .where((r) => r.shelfId == shelf.id)
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            if (loose.isNotEmpty) SectionHeader('Not filed, ${loose.length}'),
            for (final record in loose) RecordTile(record: record),
          ],
        );
      },
    ),
  );
}

/// Creates or edits a shelf.
class ShelfForm extends StatefulWidget {
  const ShelfForm({super.key, this.shelf});

  final Shelf? shelf;

  @override
  State<ShelfForm> createState() => _ShelfFormState();
}

class _ShelfFormState extends State<ShelfForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.shelf?.name);
  late final _capacity = TextEditingController(
    text: '${widget.shelf?.capacity ?? 50}',
  );

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    super.dispose();
  }

  String? _capacityError(String? value) {
    final capacity = int.tryParse(value?.trim() ?? '');
    if (capacity == null || capacity < 1) return 'Enter a whole number';
    final stored = widget.shelf == null
        ? 0
        : Crate(
            records: context.read<CollectionCubit<VinylRecord>>().items,
          ).onShelf(widget.shelf!.id);
    return capacity < stored ? 'It already holds $stored records' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final shelves = context.read<CollectionCubit<Shelf>>();
    final shelf = Shelf(
      id: widget.shelf?.id ?? newId(),
      name: _name.text.trim(),
      capacity: int.parse(_capacity.text.trim()),
    );
    widget.shelf == null ? shelves.add(shelf) : shelves.update(shelf);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.shelf == null ? 'New shelf' : 'Edit shelf',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _capacity,
          keyboardType: TextInputType.number,
          validator: _capacityError,
          decoration: const InputDecoration(labelText: 'Records it can hold'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save shelf')),
      ],
    ),
  );
}
