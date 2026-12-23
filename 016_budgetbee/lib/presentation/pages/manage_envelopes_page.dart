import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../budget_context.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import 'envelope_edit_page.dart';

/// Reorder, edit, archive and restore envelopes.
class ManageEnvelopesPage extends StatelessWidget {
  const ManageEnvelopesPage({super.key});

  void _reorder(BuildContext context, List<Envelope> items, int from, int to) {
    final next = [...items];
    next.insert(to, next.removeAt(from));
    final positions = items.map((e) => e.position).toList();
    final cubit = context.store<Envelope>();
    for (final (i, e) in next.indexed) {
      if (e.position != positions[i]) {
        cubit.update(e.copyWith(position: positions[i]));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final envelopes = context.watchBook().envelopes;
    final archived = envelopes.where((e) => e.archived).toList();
    final plan = envelopes
        .where((e) => !e.archived)
        .fold<double>(0, (sum, e) => sum + e.limit);
    return Scaffold(
      appBar: AppBar(title: const Text('Envelopes')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_envelope',
        onPressed: () => context.push<void>(const EnvelopeEditPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New envelope'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          Notice(
            'A normal month needs ${context.money(plan)}. Drag to change the order on the budget.',
            icon: Icons.calculate_outlined,
          ),
          for (final group in EnvelopeGroup.values)
            ..._group(
              context,
              group,
              envelopes.where((e) => !e.archived && e.group == group).toList(),
            ),
          if (archived.isNotEmpty) ...[
            const SectionHeader('Archived'),
            ListCard(
              indent: 70,
              children: [
                for (final e in archived)
                  ListTile(
                    leading: IconBadge(
                      iconFor(e),
                      color: context.colors.onSurfaceVariant,
                    ),
                    title: Text(e.name),
                    trailing: TextButton(
                      onPressed: () => context.store<Envelope>().update(
                        e.copyWith(archived: false),
                      ),
                      child: const Text('Restore'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _group(
    BuildContext context,
    EnvelopeGroup group,
    List<Envelope> items,
  ) => [
    if (items.isNotEmpty) ...[
      SectionHeader(group.label),
      Card(
        child: ReorderableListView(
          shrinkWrap: true,
          buildDefaultDragHandles: false,
          physics: const NeverScrollableScrollPhysics(),
          onReorderItem: (from, to) => _reorder(context, items, from, to),
          children: [
            for (final (i, e) in items.indexed)
              ListTile(
                key: ValueKey(e.id),
                contentPadding: const EdgeInsets.only(left: 14, right: 6),
                leading: IconBadge(iconFor(e), color: toneOf(context, e)),
                title: Text(e.name),
                titleTextStyle: context.text.titleSmall,
                subtitle: Text(
                  '${context.money(e.limit)} a month'
                  '${e.rollover ? ' · rolls over' : ''}',
                ),
                trailing: ReorderableDragStartListener(
                  index: i,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.drag_indicator_rounded),
                  ),
                ),
                onTap: () => context.push<void>(EnvelopeEditPage(existing: e)),
              ),
          ],
        ),
      ),
    ],
  ];
}
