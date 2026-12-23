import 'package:pantrypal/core/core.dart';

import '../../domain/pantry_event.dart';
import '../formatting.dart';
import '../widgets/event_row.dart';
import 'item_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _query = '';
  EventKind? _kind;
  String? _person;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('History')),
    body: CollectionView<PantryEvent>(
      builder: (context, events) {
        final q = _query.trim().toLowerCase();
        final visible =
            events
                .where(
                  (e) =>
                      (_kind == null || e.kind == _kind) &&
                      (_person == null || e.by == _person) &&
                      e.itemName.toLowerCase().contains(q),
                )
                .toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          itemCount: visible.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                spacing: Gap.md,
                children: [
                  SearchField(
                    hint: 'Search products',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  ChoiceChips<EventKind?>(
                    values: const [null, ...EventKind.values],
                    selected: _kind,
                    labelOf: (k) => k?.label ?? 'Everything',
                    onSelected: (k) => setState(() => _kind = k),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ChoiceChips<String?>(
                      values: [
                        null,
                        ...{for (final e in events) e.by},
                      ],
                      selected: _person,
                      labelOf: (p) => p ?? 'Everyone',
                      onSelected: (p) => setState(() => _person = p),
                    ),
                  ),
                  if (visible.isEmpty)
                    EmptyState(
                      icon: Icons.manage_search_rounded,
                      title: 'No entries match',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _kind = null;
                        _person = null;
                      }),
                    ),
                ],
              );
            }
            final i = index - 1;
            final event = visible[i];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (i == 0 || !visible[i - 1].at.isSameDay(event.at))
                  Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 4),
                    child: Text(
                      dayLabel(event.at),
                      style: context.text.titleMedium,
                    ),
                  ),
                EventRow(
                  event: event,
                  showDay: false,
                  onTap: event.itemId.isEmpty
                      ? null
                      : () => context.push<void>(ItemPage(id: event.itemId)),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}
