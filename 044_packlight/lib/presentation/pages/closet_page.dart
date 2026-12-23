import 'package:packlight/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/trip.dart';
import '../pack_context.dart';
import 'gear_page.dart';

/// Everything the user owns, with real weights and usage.
class ClosetPage extends StatefulWidget {
  const ClosetPage({super.key});

  @override
  State<ClosetPage> createState() => _ClosetPageState();
}

class _ClosetPageState extends State<ClosetPage> {
  final _search = TextEditingController();
  ItemCategory? _category;
  GearSort _sort = GearSort.name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Gear closet'),
      actions: [
        PopupMenuButton<GearSort>(
          tooltip: 'Sort',
          icon: const Icon(Icons.sort_rounded),
          initialValue: _sort,
          onSelected: (s) => setState(() => _sort = s),
          itemBuilder: (_) => const [
            PopupMenuItem(value: GearSort.name, child: Text('A to Z')),
            PopupMenuItem(
              value: GearSort.heaviest,
              child: Text('Heaviest first'),
            ),
            PopupMenuItem(value: GearSort.mostUsed, child: Text('Most used')),
          ],
        ),
        const SizedBox(width: 6),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'addGear',
      onPressed: () => context.push<void>(const GearPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add gear'),
    ),
    body: CollectionView<Gear>(
      empty: const EmptyState(
        icon: Icons.checkroom_rounded,
        title: 'Your closet is empty',
        message: 'Weigh a thing once and every list knows it from then on.',
      ),
      builder: (context, all) {
        final trips = context.watch<TripCubit>().items;
        final shown = filterGear(
          all,
          query: _search.text,
          category: _category,
          sort: _sort,
          trips: trips,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SearchField(
              controller: _search,
              hint: 'Name or note',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ChoiceChips<ItemCategory?>(
              values: const [null, ...ItemCategory.values],
              selected: _category,
              labelOf: (c) => c?.label ?? 'All',
              onSelected: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No gear matches',
                actionLabel: 'Clear filters',
                onAction: () => setState(() {
                  _search.clear();
                  _category = null;
                }),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '${plural(shown.length, 'thing')}, '
                  '${context.unit.large(shown.fold(0, (s, g) => s + g.grams))}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            for (final gear in shown)
              _GearRow(gear: gear, usage: UsageRecord.of(gear.name, trips)),
          ],
        );
      },
    ),
  );
}

class _GearRow extends StatelessWidget {
  const _GearRow({required this.gear, required this.usage});

  final Gear gear;
  final UsageRecord usage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(GearPage(gear: gear)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: gear.category.color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(gear.category.icon, color: gear.category.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gear.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  usage.packed == 0
                      ? gear.note.isEmpty
                            ? 'Not packed yet'
                            : gear.note
                      : usage.isDeadWeight
                      ? 'Packed ${usage.packed} times, never used'
                      : 'Used on ${usage.used} of ${plural(usage.packed, 'trip')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: usage.isDeadWeight
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(context.unit.small(gear.grams), style: context.text.titleSmall),
        ],
      ),
    ),
  );
}
