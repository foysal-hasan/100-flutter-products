import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/city.dart';
import '../../domain/clock_change.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import 'city_page.dart';

/// Upcoming daylight-saving changes, grouped by date.
class ClockChangesPage extends StatefulWidget {
  const ClockChangesPage({super.key});

  @override
  State<ClockChangesPage> createState() => _ClockChangesPageState();
}

class _ClockChangesPageState extends State<ClockChangesPage> {
  bool _onlyMine = true;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    final people = context.watch<CollectionCubit<Person>>().items;
    final saved = context.watch<CollectionCubit<City>>().items;
    final mine = {
      for (final city in saved) city.id: city,
      for (final p in people) p.cityId: catalogCity(p.cityId),
    }.values;
    final cities = _onlyMine ? mine : cityCatalog;
    final byDate = <DateTime, List<ClockChange>>{};
    for (final change in upcomingChanges(cities, now)) {
      final wall = change.wallBefore;
      byDate
          .putIfAbsent(DateTime.utc(wall.year, wall.month, wall.day), () => [])
          .add(change);
    }
    final steady = cities.where((c) => c.dst == DstRule.none).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Clock changes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('My cities')),
              ButtonSegment(value: false, label: Text('Every city')),
            ],
            selected: {_onlyMine},
            onSelectionChanged: (v) => setState(() => _onlyMine = v.first),
          ),
          if (byDate.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.check_circle_outline_rounded,
                title: 'Your clocks stay put',
                message: 'None of your cities use daylight saving.',
              ),
            ),
          for (final MapEntry(key: date, value: changes) in byDate.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Fmt.date(date),
                      style: context.text.titleLarge?.copyWith(fontSize: 19),
                    ),
                  ),
                  Text(
                    untilLabel(now, changes.first.at),
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Card(
              child: Column(
                children: [
                  for (final (i, change) in changes.indexed) ...[
                    if (i > 0) const Divider(indent: 56),
                    _ChangeTile(
                      change: change,
                      team: people
                          .where((p) => p.cityId == change.city.id)
                          .length,
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            '$steady of ${cities.length} cities keep the same time all year.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangeTile extends StatelessWidget {
  const _ChangeTile({required this.change, required this.team});

  final ClockChange change;
  final int team;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return ListTile(
      leading: Icon(
        change.isForward ? Icons.redo_rounded : Icons.undo_rounded,
        color: context.colors.tertiary,
      ),
      title: Text(change.city.name),
      subtitle: Text(
        '${prefs.clock(change.wallBefore)} becomes '
        '${prefs.clock(change.wallAfter)}'
        '${team == 0 ? '' : ', $team ${team == 1 ? 'teammate' : 'teammates'}'}',
      ),
      trailing: Text(
        change.isForward ? '+1 h' : '-1 h',
        style: context.text.titleSmall,
      ),
      onTap: () => context.push<void>(CityPage(cityId: change.city.id)),
    );
  }
}
