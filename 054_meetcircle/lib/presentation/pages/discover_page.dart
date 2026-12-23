import 'package:meetcircle/core/core.dart';

import '../../domain/discovery.dart';
import '../../domain/meetup.dart';
import '../widgets/cover_art.dart';
import '../widgets/event_tile.dart';
import '../widgets/events_view.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/lookups.dart';
import 'event_form_page.dart';
import 'event_page.dart';
import 'map_page.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _query = TextEditingController();
  var _filter = const EventFilter();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<EventFilter>((_) => FilterSheet(_filter));
    if (next != null) setState(() => _filter = next);
  }

  void _clear() => setState(() {
    _query.clear();
    _filter = EventFilter(sort: _filter.sort);
  });

  @override
  Widget build(BuildContext context) {
    final isHidden = context.watchHidden();
    final home = context.watchHome();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Out & about'),
        actions: [
          IconButton(
            tooltip: 'Map',
            onPressed: () => context.push<void>(MapPage(filter: _filter)),
            icon: const Icon(Icons.map_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'host',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.push<void>(const EventFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Host'),
      ),
      body: EventsView(
        builder: (context, all) {
          final events = discover(
            all,
            _filter,
            now: DateTime.now(),
            home: home,
            isHidden: isHidden,
          );
          final isPlain = _filter == EventFilter(sort: _filter.sort);
          final featured = isPlain ? events.firstOrNull : null;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _query,
                      hint: 'Event, venue or street',
                      onChanged: (v) => setState(
                        () => _filter = _filter.copyWith(query: v.trim()),
                      ),
                    ),
                  ),
                  Badge(
                    isLabelVisible: _filter.activeCount > 0,
                    label: Text('${_filter.activeCount}'),
                    child: IconButton.outlined(
                      tooltip: 'Filters',
                      onPressed: _openFilters,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final c in Category.values)
                      _CategoryDot(
                        category: c,
                        isSelected: c == _filter.category,
                        onTap: () => setState(
                          () => _filter = _filter.copyWith(
                            category: () => c == _filter.category ? null : c,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (events.isEmpty)
                EmptyState(
                  icon: Icons.event_busy_rounded,
                  title: 'No events found',
                  message: 'Loosen the filters, or host one yourself.',
                  actionLabel: isPlain ? null : 'Clear filters',
                  onAction: _clear,
                )
              else ...[
                if (featured != null) _Featured(featured),
                SectionHeader(
                  isPlain
                      ? 'Coming up'
                      : events.length == 1
                      ? '1 event'
                      : '${events.length} events',
                  actionLabel: _filter.sort.label,
                  onAction: _openFilters,
                  padding: const EdgeInsets.only(top: 18, bottom: 10),
                ),
                for (final event in events)
                  if (event != featured) EventTile(event),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryDot extends StatelessWidget {
  const _CategoryDot({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: Semantics(
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: Column(
          children: [
            CircleAvatar(
              radius: 29,
              backgroundColor: isSelected
                  ? category.color
                  : context.colors.surfaceContainerLowest,
              child: Icon(
                category.icon,
                color: isSelected ? Colors.white : context.colors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(category.label, style: context.text.labelMedium),
          ],
        ),
      ),
    ),
  );
}

class _Featured extends StatelessWidget {
  const _Featured(this.event);

  final Meetup event;

  @override
  Widget build(BuildContext context) {
    final (status, _) = eventStatus(context, event);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => context.push<void>(EventPage(id: event.id)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 236,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CoverArt.of(event),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.25, 1],
                      colors: [Colors.transparent, Color(0xE61C0F0A)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8F1),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          status,
                          style: context.text.labelMedium?.copyWith(
                            color: const Color(0xFF2B1A10),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${dayLabel(event.startsAt)}, '
                        '${Fmt.time(event.startsAt)}  ·  ${event.place.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
