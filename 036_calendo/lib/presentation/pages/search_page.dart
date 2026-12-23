import 'package:calendo/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/event.dart';
import '../../domain/event_search.dart';
import '../calendar_context.dart';
import '../widgets/event_widgets.dart';

/// Searches a year either side of today.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _text = TextEditingController();
  EventQuery _query = const EventQuery();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(EventQuery query) => setState(() => _query = query);

  void _reset() {
    _text.clear();
    _set(const EventQuery());
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final contacts = context.watch<CollectionCubit<Contact>>().state.items;
    final calendars = context
        .watch<CollectionCubit<EventCalendar>>()
        .state
        .items;
    final results = _query.apply(
      context.occurrences(addDays(now, -365), addDays(now, 366)),
      now: now,
      guestNames: {for (final c in contacts) c.id: c.name},
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            tooltip: _query.newestFirst ? 'Latest first' : 'Earliest first',
            onPressed: () =>
                _set(_query.copyWith(newestFirst: !_query.newestFirst)),
            icon: Icon(
              _query.newestFirst
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SearchField(
              controller: _text,
              hint: 'Title, place, notes or guest',
              onChanged: (v) => _set(_query.copyWith(text: v)),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                for (final period in SearchPeriod.values)
                  _Filter(
                    label: period.label,
                    selected: _query.period == period,
                    onTap: () => _set(_query.copyWith(period: period)),
                  ),
                _Filter(
                  label: 'With guests',
                  selected: _query.withGuestsOnly,
                  onTap: () => _set(
                    _query.copyWith(withGuestsOnly: !_query.withGuestsOnly),
                  ),
                ),
                for (final c in calendars)
                  _Filter(
                    label: c.name,
                    selected: _query.calendarIds.contains(c.id),
                    onTap: () => _set(
                      _query.copyWith(
                        calendarIds: _query.calendarIds.contains(c.id)
                            ? ({..._query.calendarIds}..remove(c.id))
                            : {..._query.calendarIds, c.id},
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 16, 8),
            child: Text(
              results.length == 1 ? '1 result' : '${results.length} results',
              style: context.text.labelMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching events',
                    message: 'Try fewer words or a wider period.',
                    actionLabel: 'Clear filters',
                    onAction: _reset,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    itemCount: results.length,
                    itemBuilder: (context, i) =>
                        EventRow(event: results[i], showDate: true),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(
        color: selected ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}
