import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../widgets/entry_tile.dart';
import '../work_context.dart';
import 'entry_editor_page.dart';

enum _Billing { all, unbilled, invoiced, internal }

/// Every entry, searchable and filtered by project and billing state.
class EntriesPage extends StatefulWidget {
  const EntriesPage({super.key});

  @override
  State<EntriesPage> createState() => _EntriesPageState();
}

class _EntriesPageState extends State<EntriesPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _projectId;
  _Billing _billing = _Billing.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _projectId = null;
      _billing = _Billing.all;
    });
  }

  bool _matches(TimeEntry e, Map<String, Project> projects) {
    final project = projects[e.projectId];
    final charged = e.billable && (project?.isBillable ?? false);
    return (_projectId == null || e.projectId == _projectId) &&
        '${e.note} ${e.task} ${project?.name}'.toLowerCase().contains(
          _query.trim().toLowerCase(),
        ) &&
        switch (_billing) {
          _Billing.all => true,
          _Billing.unbilled => charged && !e.isInvoiced,
          _Billing.invoiced => e.isInvoiced,
          _Billing.internal => !charged,
        };
  }

  @override
  Widget build(BuildContext context) {
    final projects = {for (final p in context.all<Project>()) p.id: p};
    return Scaffold(
      appBar: AppBar(title: const Text('Time entries')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_entry',
        tooltip: 'Add manual entry',
        onPressed: () => context.push<void>(const EntryEditorPage()),
        child: const Icon(Icons.more_time_rounded),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SearchField(
              controller: _search,
              hint: 'Search notes, tasks and projects',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          ChoiceChips<_Billing>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            values: _Billing.values,
            selected: _billing,
            labelOf: (b) => switch (b) {
              _Billing.all => 'All',
              _Billing.unbilled => 'Unbilled',
              _Billing.invoiced => 'Invoiced',
              _Billing.internal => 'Not billable',
            },
            onSelected: (b) => setState(() => _billing = b),
          ),
          const SizedBox(height: 8),
          ChoiceChips<String?>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            values: [null, ...projects.keys],
            selected: _projectId,
            labelOf: (id) => id == null ? 'Any project' : projects[id]!.name,
            onSelected: (id) => setState(() => _projectId = id),
          ),
          Expanded(
            child: CollectionView<TimeEntry>(
              empty: const EmptyState(
                icon: Icons.timer_off_outlined,
                title: 'No time logged',
              ),
              builder: (context, items) {
                final shown = items.where((e) => _matches(e, projects)).toList()
                  ..sort((a, b) => b.start.compareTo(a.start));
                if (shown.isEmpty) {
                  return EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: 'No matching entries',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  );
                }
                final days = {for (final e in shown) e.start.dateOnly}.toList();
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: days.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          '${countLabel(shown.length, 'entry', 'entries')}, '
                          '${formatHours(totalTime(shown))}, '
                          '${context.money(context.earned(shown))}',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    final day = days[i - 1];
                    final entries = shown
                        .where((e) => e.start.isSameDay(day))
                        .toList();
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  Fmt.weekday(day),
                                  style: context.text.titleMedium,
                                ),
                              ),
                              Text(
                                formatHours(totalTime(entries)),
                                style: context.text.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        ListCard(
                          children: [
                            for (final e in entries) EntryTile(entry: e),
                          ],
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
