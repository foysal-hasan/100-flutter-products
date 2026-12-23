import 'package:parcelo/core/core.dart';

import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/shipment_card.dart';

class ArchivePage extends StatefulWidget {
  const ArchivePage({super.key});

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Archive')),
    body: CollectionView<Shipment>(
      builder: (context, all) {
        final now = DateTime.now();
        final days = context.prefs.autoArchiveDays;
        final query = _search.text.trim().toLowerCase();
        final archived = all.where((s) => s.isArchivedAt(now, days)).toList();
        final shown =
            archived
                .where(
                  (s) => '${s.title} ${s.code} ${s.party}'
                      .toLowerCase()
                      .contains(query),
                )
                .toList()
              ..sort(
                (a, b) =>
                    (b.finishedAt ?? b.eta).compareTo(a.finishedAt ?? a.eta),
              );
        if (archived.isEmpty) {
          return const EmptyState(
            icon: Icons.archive_outlined,
            title: 'The archive is empty',
            message: 'Finished parcels move here by themselves.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Name, shop or code',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No parcels match',
                actionLabel: 'Clear search',
                onAction: () => setState(_search.clear),
              )
            else
              ShipmentList(shipments: shown),
          ],
        );
      },
    ),
  );
}
