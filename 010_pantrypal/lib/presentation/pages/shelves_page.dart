import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_spot.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/item_row.dart';
import '../widgets/shelf.dart';
import 'add_page.dart';
import 'spots_page.dart';

enum _Filter {
  all('All'),
  soon('Use soon'),
  low('Running low'),
  open('Opened');

  const _Filter(this.label);

  final String label;
}

enum _Sort { expiry, name, value }

class ShelvesPage extends StatefulWidget {
  const ShelvesPage({super.key});

  @override
  State<ShelvesPage> createState() => _ShelvesPageState();
}

class _ShelvesPageState extends State<ShelvesPage> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;
  _Sort _sort = _Sort.expiry;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(PantryItem i, int soonDays) {
    final q = _search.text.trim().toLowerCase();
    return (q.isEmpty ||
            i.name.toLowerCase().contains(q) ||
            i.group.label.toLowerCase().contains(q)) &&
        switch (_filter) {
          _Filter.all => true,
          _Filter.soon => switch (i.freshness(Clock.now(), soonDays)) {
            Freshness.soon || Freshness.expired => true,
            _ => false,
          },
          _Filter.low => i.isLow,
          _Filter.open => i.batches.any((b) => b.openedOn != null),
        };
  }

  int _compare(PantryItem a, PantryItem b) {
    final order = switch (_sort) {
      _Sort.name => 0,
      _Sort.value => b.value.compareTo(a.value),
      // Items without stock go last.
      _Sort.expiry => (a.nextExpiry ?? DateTime(9999)).compareTo(
        b.nextExpiry ?? DateTime(9999),
      ),
    };
    return order != 0 ? order : a.name.compareTo(b.name);
  }

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shelves'),
        actions: [
          IconButton(
            tooltip: preferences.shelfView ? 'Show as list' : 'Show shelves',
            onPressed: () => context.read<PreferencesCubit>().setShelfView(
              !preferences.shelfView,
            ),
            icon: Icon(
              preferences.shelfView ? Icons.view_list_rounded : Icons.shelves,
            ),
          ),
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _Sort.expiry, child: Text('Expiry date')),
              PopupMenuItem(value: _Sort.name, child: Text('Name')),
              PopupMenuItem(value: _Sort.value, child: Text('Value')),
            ],
          ),
          IconButton(
            tooltip: 'Storage places',
            onPressed: () => context.push<void>(const SpotsPage()),
            icon: const Icon(Icons.edit_location_alt_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add food',
        heroTag: 'shelves_add',
        onPressed: () => context.push<void>(const AddPage()),
        child: const Icon(Icons.add_rounded),
      ),
      body: CollectionView<PantryItem>(
        builder: (context, items) {
          final spots = context.watch<CollectionCubit<StorageSpot>>().items;
          final visible =
              items.where((i) => _matches(i, preferences.soonDays)).toList()
                ..sort(_compare);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              SearchField(
                controller: _search,
                hint: 'Search ${items.length} products',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Gap.md),
              ChoiceChips<_Filter>(
                values: _Filter.values,
                selected: _filter,
                labelOf: (f) => f.label,
                onSelected: (f) => setState(() => _filter = f),
              ),
              if (visible.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Nothing here',
                  message: 'Try another filter or a shorter name.',
                  actionLabel: 'Show everything',
                  onAction: () => setState(() {
                    _search.clear();
                    _filter = _Filter.all;
                  }),
                ),
              for (final spot in spots)
                if (visible.any((i) => i.spotId == spot.id))
                  _SpotSection(
                    spot: spot,
                    items: visible.where((i) => i.spotId == spot.id).toList(),
                    shelves: preferences.shelfView,
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _SpotSection extends StatelessWidget {
  const _SpotSection({
    required this.spot,
    required this.items,
    required this.shelves,
  });

  final StorageSpot spot;
  final List<PantryItem> items;
  final bool shelves;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Row(
          spacing: Gap.sm,
          children: [
            Icon(spotIcon(spot.kind), size: 21, color: context.colors.primary),
            Expanded(child: Text(spot.name, style: context.text.titleLarge)),
            Text(
              countLabel(items.length, 'product'),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      if (shelves)
        ShelfUnit(kind: spot.kind, items: items)
      else
        for (final i in items) ItemRow(i),
    ],
  );
}
