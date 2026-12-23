import 'package:parcelo/core/core.dart';

import '../../domain/parcel_group.dart';
import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/shipment_card.dart';
import 'add_parcel_page.dart';
import 'archive_page.dart';
import 'inbox_page.dart';

enum _Direction {
  all('All'),
  incoming('Incoming'),
  outgoing('Sent');

  const _Direction(this.label);

  final String label;
}

class ParcelsPage extends StatefulWidget {
  const ParcelsPage({super.key});

  @override
  State<ParcelsPage> createState() => _ParcelsPageState();
}

class _ParcelsPageState extends State<ParcelsPage> {
  final _search = TextEditingController();
  _Direction _direction = _Direction.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _direction = _Direction.all;
  });

  void _track() => context.push<void>(const AddParcelPage());

  Future<void> _refresh() => context.read<CollectionCubit<Shipment>>().load();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Parcelo'),
      actions: const [InboxButton()],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'track',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: _track,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Track'),
    ),
    body: CollectionView<Shipment>(
      empty: EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Nothing on the way',
        message: 'Paste a tracking code and follow it from here.',
        actionLabel: 'Track a parcel',
        onAction: _track,
      ),
      builder: (context, all) {
        final now = DateTime.now();
        final days = context.prefs.autoArchiveDays;
        final query = _search.text.trim().toLowerCase();
        final current = all.where((s) => !s.isArchivedAt(now, days)).toList();
        final visible = current.where(
          (s) =>
              (_direction == _Direction.all ||
                  s.isOutgoing == (_direction == _Direction.outgoing)) &&
              '${s.title} ${s.code} ${s.party} ${s.carrier.label}'
                  .toLowerCase()
                  .contains(query),
        );
        final groups = groupParcels(visible, now);
        final archived = all.length - current.length;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              _Headline(shipments: current),
              const SizedBox(height: 14),
              SearchField(
                controller: _search,
                hint: 'Name, shop or code',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ChoiceChips<_Direction>(
                values: _Direction.values,
                selected: _direction,
                labelOf: (d) => d.label,
                onSelected: (d) => setState(() => _direction = d),
              ),
              if (groups.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No parcels match',
                  message: archived == 0 ? null : 'Older ones are archived.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              for (final MapEntry(key: group, value: parcels)
                  in groups.entries) ...[
                SectionHeader(
                  group.label,
                  padding: const EdgeInsets.only(top: 22, bottom: 10),
                ),
                if (group == ParcelGroup.arrived)
                  ShipmentList(shipments: parcels)
                else
                  for (final parcel in parcels)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ShipmentCard(shipment: parcel),
                    ),
              ],
              if (archived > 0) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.push<void>(const ArchivePage()),
                  child: Text('$archived in the archive'),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}

/// One sentence that sums up the day.
class _Headline extends StatelessWidget {
  const _Headline({required this.shipments});

  final List<Shipment> shipments;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    int count(ParcelGroup group) => shipments
        .where((s) => !s.isOutgoing && ParcelGroup.of(s, now) == group)
        .length;
    final today = count(ParcelGroup.today);
    final waiting = count(ParcelGroup.action);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          today == 0
              ? 'Nothing due today'
              : today == 1
              ? 'One parcel arrives today'
              : '$today parcels arrive today',
          style: context.text.headlineSmall,
        ),
        if (waiting > 0)
          Text(
            waiting == 1
                ? 'Another one is waiting for you.'
                : '$waiting more are waiting for you.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
