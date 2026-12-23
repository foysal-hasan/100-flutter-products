import 'package:starchart/core/core.dart';

import '../../domain/events.dart';
import '../sky_context.dart';
import '../widgets/event_tile.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  EventKind? _kind;

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final events = sky
        .events()
        .where((e) => _kind == null || e.kind == _kind)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: CollectionView<MeteorShower>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            ChoiceChips<EventKind?>(
              values: const [null, ...EventKind.values],
              selected: _kind,
              labelOf: (k) => k?.label ?? 'All',
              onSelected: (k) => setState(() => _kind = k),
            ),
            if (events.isEmpty)
              EmptyState(
                icon: Icons.event_busy_outlined,
                title: 'Nothing in the next year',
                actionLabel: 'Show all events',
                onAction: () => setState(() => _kind = null),
              ),
            for (final (i, e) in events.indexed) ...[
              if (i == 0 || events[i - 1].at.month != e.at.month)
                SectionHeader(
                  Fmt.pattern('MMMM y', e.at),
                  padding: EdgeInsets.only(top: i == 0 ? 18 : 14, bottom: 10),
                ),
              EventTile(event: e, site: sky.site),
            ],
          ],
        ),
      ),
    );
  }
}
