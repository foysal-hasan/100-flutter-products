import 'package:pulsefit/core/core.dart';

import '../../domain/coach.dart';
import '../../domain/weekly_stats.dart';
import '../../domain/workout.dart';
import '../training_context.dart';
import '../widgets/effort_picker.dart';

/// Shown right after a workout is saved.
class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key, required this.logId});

  final String logId;

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  final _notes = TextEditingController();
  int _effort = 0;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _done(WorkoutLog log) {
    context.read<CollectionCubit<WorkoutLog>>().update(
      log.copyWith(notes: _notes.text.trim(), effort: _effort),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final logs = context.watchLogs();
    final log = logs.where((l) => l.id == widget.logId).firstOrNull;
    if (log == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'The workout could not be saved',
        ),
      );
    }
    final unit = context.unit;
    final goal = context.weeklyGoal;
    final records = recordsIn(log, logs);
    final week = WeeklyStats(logs, log.date);
    final previous = logs
        .where((l) => l.id != log.id && l.programId == log.programId)
        .firstOrNull;
    final change = previous == null || previous.volume == 0
        ? null
        : log.volume / previous.volume - 1;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          children: [
            Icon(
              Icons.emoji_events_rounded,
              size: 72,
              color: context.colors.tertiary,
            ),
            const SizedBox(height: Gap.md),
            Text(
              records.isEmpty ? 'Work done' : 'New personal best',
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: Gap.xs),
            Text(
              '${log.title} · workout ${week.workouts} of $goal this week',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xl),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Time',
                    value: Fmt.clock(Duration(seconds: log.seconds)),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Volume',
                    value: unit.volume(log.volume),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Sets',
                    value: '${log.workingSets.length}',
                  ),
                ),
              ],
            ),
            if (change != null) ...[
              const SizedBox(height: Gap.md),
              Text(
                '${Fmt.percent(change.abs())} ${change >= 0 ? 'more' : 'less'} volume than last time',
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  color: change >= 0
                      ? const Color(0xFF2FB673)
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ],
            if (records.isNotEmpty) ...[
              const SectionHeader('Records'),
              for (final r in records)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.workspace_premium_rounded,
                    color: context.colors.tertiary,
                  ),
                  title: Text(r.exercise),
                  subtitle: Text('Was ${unit.format(r.previous)}'),
                  trailing: Text(
                    unit.format(r.weight),
                    style: context.text.titleMedium,
                  ),
                ),
            ],
            const SectionHeader('How hard was it?'),
            EffortPicker(
              value: _effort,
              onChanged: (value) => setState(() => _effort = value),
            ),
            const SizedBox(height: Gap.lg),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Notes for next time',
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: () => _done(log),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
