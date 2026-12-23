import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../fleet_scope.dart';

/// Every recorded change, for the fleet or one vehicle.
class AuditPage extends StatefulWidget {
  const AuditPage({super.key, this.vehicleId});

  final String? vehicleId;

  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final query = _search.text.trim().toLowerCase();
    final id = widget.vehicleId;
    final entries =
        context
            .watch<CollectionCubit<AuditEntry>>()
            .items
            .where(
              (e) =>
                  (id == null || e.vehicleId == id) &&
                  '${e.actor} ${e.text}'.toLowerCase().contains(query),
            )
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          id == null ? 'Audit trail' : 'Changes to ${fleet.vehicleName(id)}',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchField(
              controller: _search,
              hint: 'Person or change',
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? EmptyState(
                    icon: Icons.history_rounded,
                    title: 'No changes found',
                    actionLabel: query.isEmpty ? null : 'Clear search',
                    onAction: () => setState(_search.clear),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: entries.length,
                    itemBuilder: (_, i) => AuditRow(entries[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class AuditRow extends StatelessWidget {
  const AuditRow(this.entry, {super.key});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Avatar(entry.actor, size: 32),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: entry.actor,
                  style: context.text.titleSmall,
                  children: [
                    TextSpan(
                      text: ' ${entry.text}',
                      style: context.text.bodyMedium,
                    ),
                  ],
                ),
              ),
              Text(
                '${Fmt.dayMonth(entry.at)}, ${Fmt.time(entry.at)}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
