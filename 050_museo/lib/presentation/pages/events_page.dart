import 'package:museo/core/core.dart';

import '../../domain/visit.dart';
import '../widgets/bits.dart';
import '../widgets/event_row.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  static const _all = 'All';
  String _kind = _all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Talks and workshops')),
    body: CollectionView<MuseumEvent>(
      empty: const EmptyState(
        icon: Icons.event_outlined,
        title: 'Nothing scheduled',
      ),
      builder: (context, all) {
        final now = DateTime.now();
        final events =
            all
                .where(
                  (e) =>
                      e.start.isAfter(now) &&
                      (_kind == _all || e.kind == _kind),
                )
                .toList()
              ..sort((a, b) => a.start.compareTo(b.start));
        return Column(
          children: [
            ChoiceChips<String>(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              values: {_all, ...all.map((e) => e.kind)}.toList(),
              selected: _kind,
              onSelected: (k) => setState(() => _kind = k),
            ),
            Expanded(
              child: events.isEmpty
                  ? EmptyState(
                      icon: Icons.event_busy_outlined,
                      title: 'No upcoming events of this kind',
                      actionLabel: 'Show all',
                      onAction: () => setState(() => _kind = _all),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      itemCount: events.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (_, i) => EventRow(event: events[i]),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class EventPage extends StatelessWidget {
  const EventPage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<MuseumEvent>>();
    final event = cubit.byId(eventId);
    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'Event not found',
        ),
      );
    }
    final problem = event.joinProblem(cubit.items, DateTime.now());
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: event.going
              ? OutlinedButton(
                  onPressed: () {
                    cubit.update(event.copyWith(going: false));
                    showUndo(
                      context,
                      'Your place was released',
                      () => cubit.update(event),
                    );
                  },
                  child: const Text('Give up my place'),
                )
              : FilledButton(
                  onPressed: problem != null
                      ? null
                      : () async {
                          if (await cubit.update(event.copyWith(going: true)) &&
                              context.mounted) {
                            context.toast('You have a place');
                          }
                        },
                  child: Text(problem ?? 'Reserve a free place'),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            event.kind,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(event.title, style: context.text.headlineLarge),
          const SizedBox(height: Gap.lg),
          Text(
            event.about,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: Gap.xl),
          AppCard(
            child: Column(
              children: [
                InfoRow('Date', Fmt.weekday(event.start)),
                InfoRow(
                  'Time',
                  '${Fmt.time(event.start)} to ${Fmt.time(event.end)}',
                ),
                InfoRow('Place', event.place),
                InfoRow('With', event.host),
                InfoRow('Places left', '${event.left} of ${event.capacity}'),
              ],
            ),
          ),
          if (event.going) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              color: context.colors.tertiary.withValues(alpha: 0.14),
              child: const RowTile(
                padding: EdgeInsets.zero,
                leading: IconBadge(Icons.check_rounded),
                title: 'You have a place',
                subtitle: 'Included with admission',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
