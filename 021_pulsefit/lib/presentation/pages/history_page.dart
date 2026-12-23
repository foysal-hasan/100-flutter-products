import 'package:flutter/services.dart';
import 'package:pulsefit/core/core.dart';

import '../../domain/weekly_stats.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import '../widgets/month_calendar.dart';
import '../widgets/workout_tile.dart';

/// Calendar and searchable list of every workout.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const _all = 'All';
  final _search = TextEditingController();
  String _title = _all;
  DateTime? _day;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _title = _all;
    _day = null;
  });

  Future<void> _export(List<WorkoutLog> logs) async {
    await Clipboard.setData(ClipboardData(text: workoutsCsv(logs)));
    if (mounted) context.toast('${logs.length} workouts copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watchLogs();
    final query = _search.text.trim().toLowerCase();
    final visible = [
      for (final log in logs)
        if ((_title == _all || log.title == _title) &&
            (_day == null || log.date.isSameDay(_day!)) &&
            (query.isEmpty ||
                '${log.title} ${log.notes} ${log.exerciseNames.join(' ')}'
                    .toLowerCase()
                    .contains(query)))
          log,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: visible.isEmpty ? null : () => _export(visible),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          MonthCalendar(
            marked: {for (final log in logs) log.date.dateOnly},
            selected: _day,
            onSelected: (day) =>
                setState(() => _day = day == _day ? null : day),
          ),
          const SizedBox(height: Gap.lg),
          SearchField(
            controller: _search,
            hint: 'Workout, exercise or note',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<String>(
            values: [_all, ...logs.map((l) => l.title).toSet()],
            selected: _title,
            onSelected: (value) => setState(() => _title = value),
          ),
          const SizedBox(height: Gap.md),
          if (visible.isEmpty)
            EmptyState(
              icon: Icons.event_busy_rounded,
              title: logs.isEmpty ? 'No workouts yet' : 'Nothing matches',
              actionLabel: logs.isEmpty ? null : 'Clear filters',
              onAction: _clear,
            )
          else
            Text(
              '${visible.length} workouts · ${context.unit.volume(visible.fold(0, (s, l) => s + l.volume))}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final log in visible) WorkoutTile(log),
        ],
      ),
    );
  }
}
