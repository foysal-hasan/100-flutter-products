import 'package:stockroom/core/core.dart';

import '../../domain/audit.dart';
import '../widgets/blocks.dart';

class AuditTile extends StatelessWidget {
  const AuditTile(this.entry, {super.key});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) => InfoTile(
    leading: Avatar(entry.actor, size: 34),
    title: entry.summary,
    titleLines: 2,
    subtitle: '${entry.actor} · ${entry.area} · ${Fmt.ago(entry.at)}',
  );
}

/// Append-only history of changes, grouped by day.
class AuditPage extends StatefulWidget {
  const AuditPage({super.key});

  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  final _search = TextEditingController();
  var _area = 'All';
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Audit trail')),
    body: CollectionView<AuditEntry>(
      builder: (context, items) {
        final areas = {for (final e in items) e.area}.toList()..sort();
        final shown =
            items
                .where(
                  (e) =>
                      (_area == 'All' || e.area == _area) &&
                      '${e.actor} ${e.summary}'.toLowerCase().contains(_query),
                )
                .toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        final days = <DateTime, List<AuditEntry>>{};
        for (final e in shown) {
          days.putIfAbsent(e.at.dateOnly, () => []).add(e);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            SearchField(
              controller: _search,
              hint: 'Person or change',
              onChanged: (q) => setState(() => _query = q.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            ChoiceChips<String>(
              values: ['All', ...areas],
              selected: _area,
              onSelected: (a) => setState(() => _area = a),
            ),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.history_rounded,
                title: 'No matching changes',
                actionLabel: 'Clear filters',
                onAction: () {
                  _search.clear();
                  setState(() {
                    _area = 'All';
                    _query = '';
                  });
                },
              ),
            for (final MapEntry(:key, :value) in days.entries) ...[
              SectionHeader(
                key.isSameDay(DateTime.now()) ? 'Today' : Fmt.weekday(key),
                padding: const EdgeInsets.only(top: 20, bottom: 10),
              ),
              RowGroup(children: [for (final e in value) AuditTile(e)]),
            ],
          ],
        );
      },
    ),
  );
}
