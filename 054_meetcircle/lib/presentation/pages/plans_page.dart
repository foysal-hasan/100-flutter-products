import 'package:meetcircle/core/core.dart';

import '../widgets/event_tile.dart';
import '../widgets/events_view.dart';
import '../widgets/month_grid.dart';

/// The user's own calendar: everything answered or hosted, by day.
class PlansPage extends StatefulWidget {
  const PlansPage({super.key});

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  late DateTime _month;
  DateTime? _day;
  bool _showsPast = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _moveMonth(int by) => setState(() {
    _month = DateTime(_month.year, _month.month + by);
    _day = null;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Plans')),
    body: EventsView(
      builder: (context, all) {
        final now = DateTime.now();
        final mine = all.where((e) => e.mine != null).toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        final shown = _day != null
            ? mine.where((e) => e.startsAt.isSameDay(_day!)).toList()
            : _showsPast
            ? mine.where((e) => e.isPast(now)).toList().reversed.toList()
            : mine.where((e) => !e.isPast(now)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            AppCard(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: MonthGrid(
                month: _month,
                selected: _day,
                events: mine,
                onMove: _moveMonth,
                onSelected: (day) => setState(
                  () =>
                      _day = _day != null && day.isSameDay(_day!) ? null : day,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_day == null)
              ChoiceChips<bool>(
                values: const [false, true],
                selected: _showsPast,
                labelOf: (past) => past ? 'Past' : 'Upcoming',
                onSelected: (v) => setState(() => _showsPast = v),
              )
            else
              SectionHeader(
                Fmt.pattern('EEEE, d MMMM', _day!),
                actionLabel: 'Show all',
                onAction: () => setState(() => _day = null),
                padding: EdgeInsets.zero,
              ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.event_available_outlined,
                title: _day != null
                    ? 'Nothing planned'
                    : _showsPast
                    ? 'No past events'
                    : 'No plans yet',
                message: _day != null || _showsPast
                    ? null
                    : 'Join something and it shows up here.',
                actionLabel: _day == null && !_showsPast ? 'Find events' : null,
                onAction: () => AppShell.goTo(context, 0),
              ),
            for (final event in shown) EventTile(event, showsDistance: false),
          ],
        );
      },
    ),
  );
}
