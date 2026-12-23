import 'package:pipeline_crm/core/core.dart';

import '../../domain/audit.dart';
import '../widgets/audit_tile.dart';
import '../widgets/deal_card.dart';

/// Append-only history of changes, grouped by day.
class AuditPage extends StatefulWidget {
  const AuditPage({super.key});

  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  AuditKind? _kind;
  var _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Audit trail')),
    body: CollectionView<AuditEntry>(
      builder: (context, items) {
        final shown =
            items
                .where(
                  (e) =>
                      (_kind == null || e.kind == _kind) &&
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
              hint: 'Person or change',
              onChanged: (q) => setState(() => _query = q.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            ChoiceChips<AuditKind?>(
              values: const [null, ...AuditKind.values],
              selected: _kind,
              labelOf: (k) => k?.label ?? 'All',
              onSelected: (k) => setState(() => _kind = k),
            ),
            if (shown.isEmpty)
              const EmptyState(
                icon: Icons.history_rounded,
                title: 'No matching changes',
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
