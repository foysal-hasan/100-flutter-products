import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/packing.dart';
import '../../domain/site.dart';
import '../camp_desk.dart';
import 'gear_page.dart';

/// Checklist of one trip.
class PackingPage extends StatefulWidget {
  const PackingPage({super.key, required this.booking});

  final Booking booking;

  @override
  State<PackingPage> createState() => _PackingPageState();
}

class _PackingPageState extends State<PackingPage> {
  bool _openOnly = false;

  Future<void> _create() async {
    final site = context.read<CollectionCubit<Campsite>>().byId(
      widget.booking.siteId,
    );
    if (site != null) await context.createPackingList(widget.booking, site);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<GearItem>>();
    final all = cubit.items
        .where((g) => g.bookingId == widget.booking.id)
        .toList();
    final packed = all.where((g) => g.packed).length;
    final shown = all.where((g) => !_openOnly || !g.packed);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.booking.siteName),
        actions: [
          if (all.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _openOnly = !_openOnly),
              child: Text(_openOnly ? 'Show all' : 'Hide packed'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: all.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'add_gear',
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              onPressed: () => context.sheet<void>(
                (_) => GearForm(bookingId: widget.booking.id),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add item'),
            ),
      body: all.isEmpty
          ? EmptyState(
              icon: Icons.backpack_outlined,
              title: 'No packing list yet',
              message:
                  'Build one from your essentials and what this plot, '
                  'site and season need.',
              actionLabel: 'Create list',
              onAction: _create,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                AppCard(
                  child: Row(
                    children: [
                      ProgressRing(
                        value: packed / all.length,
                        size: 92,
                        thickness: 10,
                        color: context.colors.tertiary,
                        child: Text(
                          Fmt.percent(packed / all.length),
                          style: context.text.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              packed == all.length
                                  ? 'Ready to go'
                                  : '${all.length - packed} to go',
                              style: context.text.headlineSmall,
                            ),
                            Text(
                              '$packed of ${all.length} packed',
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                for (final group in gearGroups)
                  if (shown.any((g) => g.group == group)) ...[
                    SectionHeader(
                      group,
                      padding: const EdgeInsets.only(top: 20, bottom: 8),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (final item in shown.where(
                            (g) => g.group == group,
                          ))
                            CheckboxListTile(
                              controlAffinity: ListTileControlAffinity.leading,
                              value: item.packed,
                              onChanged: (v) =>
                                  cubit.update(item.copyWith(packed: v)),
                              title: Text(
                                item.name,
                                style: item.packed
                                    ? TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        color: context.colors.onSurfaceVariant,
                                      )
                                    : null,
                              ),
                              secondary: IconButton(
                                tooltip: 'Remove ${item.name}',
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () => removeGear(context, item),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
    );
  }
}
