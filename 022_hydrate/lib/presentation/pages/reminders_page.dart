import 'package:hydrate/core/core.dart';

import '../../domain/rhythm.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/rhythm_tiles.dart';

/// Reminder rules with a live preview of today's plan.
class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    final book = context.watchBook();
    final plan = planReminders(
      rhythm: prefs.rhythm,
      everyMinutes: prefs.everyMinutes,
      goal: book.goalOn(now),
      total: book.totalOn(now),
      now: now,
      skipWhenAhead: prefs.skipWhenAhead,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Plan my drinks'),
                  subtitle: const Text('Shows the next sip on your home tab'),
                  value: prefs.reminders,
                  onChanged: (v) => cubit.save(prefs.copyWith(reminders: v)),
                ),
                const Divider(indent: 16),
                const RhythmTiles(),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Every'),
                  trailing: DropdownButton<int>(
                    value: prefs.everyMinutes,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final m in const [45, 60, 90, 120, 180])
                        DropdownMenuItem(
                          value: m,
                          child: Text(m % 60 == 0 ? '${m ~/ 60} h' : '$m min'),
                        ),
                    ],
                    onChanged: (v) =>
                        cubit.save(prefs.copyWith(everyMinutes: v)),
                  ),
                ),
                const Divider(indent: 16),
                SwitchListTile(
                  title: const Text('Skip when I am ahead'),
                  subtitle: const Text('Drops slots you have already covered'),
                  value: prefs.skipWhenAhead,
                  onChanged: (v) =>
                      cubit.save(prefs.copyWith(skipWhenAhead: v)),
                ),
              ],
            ),
          ),
          if (prefs.reminders) ...[
            const SectionHeader('Today'),
            for (final (i, reminder) in plan.indexed)
              _Slot(reminder, isLast: i == plan.length - 1),
          ],
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot(this.reminder, {required this.isLast});

  final Reminder reminder;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final past = !reminder.at.isAfter(DateTime.now());
    final active = reminder.amount > 0;
    final muted = context.colors.onSurfaceVariant;
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              Fmt.time(reminder.at),
              style: context.text.titleSmall?.copyWith(
                color: active ? null : muted,
              ),
            ),
          ),
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: context.colors.outlineVariant,
                  ),
                ),
                Icon(
                  active ? Icons.water_drop_rounded : Icons.circle_outlined,
                  size: active ? 18 : 12,
                  color: active ? context.colors.primary : muted,
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast
                        ? Colors.transparent
                        : context.colors.outlineVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Text(
              past
                  ? 'Passed'
                  : reminder.skipped
                  ? 'Skipped, you are ahead'
                  : 'Drink ${context.unit.format(reminder.amount)}',
              style: active
                  ? context.text.titleSmall
                  : context.text.bodyMedium?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
