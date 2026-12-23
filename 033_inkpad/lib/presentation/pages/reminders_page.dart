import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_visuals.dart';

/// Reminders whose time has come.
int dueReminders(BuildContext context) =>
    groupReminders(
      context.watch<CollectionCubit<Note>>().state.items,
      DateTime.now(),
    )[ReminderGroup.overdue]?.length ??
    0;

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  static const _titles = {
    ReminderGroup.overdue: 'Waiting for you',
    ReminderGroup.today: 'Later today',
    ReminderGroup.week: 'This week',
    ReminderGroup.later: 'Later',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reminders')),
    body: CollectionView<Note>(
      builder: (context, notes) {
        final groups = groupReminders(notes, DateTime.now());
        if (groups.isEmpty) {
          return const EmptyState(
            icon: Icons.alarm_rounded,
            title: 'No reminders',
            message: 'Open a note and tap the alarm to be reminded of it.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            for (final group in ReminderGroup.values)
              if (groups[group] case final entries?) ...[
                SectionHeader(
                  _titles[group]!,
                  padding: const EdgeInsets.only(top: Gap.lg, bottom: 10),
                ),
                for (final note in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReminderCard(
                      note: note,
                      overdue: group == ReminderGroup.overdue,
                    ),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.note, required this.overdue});

  final Note note;
  final bool overdue;

  void _set(BuildContext context, Reminder? reminder, String message) {
    final cubit = context.read<CollectionCubit<Note>>()
      ..update(note.copyWith(reminder: () => reminder));
    context.undoToast(message, () => cubit.update(note));
  }

  void _complete(BuildContext context) {
    final next = note.reminder!.next(DateTime.now());
    _set(
      context,
      next,
      next == null ? 'Reminder done' : 'Next on ${Fmt.weekday(next.at)}',
    );
  }

  void _snooze(BuildContext context, DateTime until) => _set(
    context,
    Reminder(until, repeat: note.reminder!.repeat),
    'Snoozed until ${Fmt.pattern('EEE HH:mm', until)}',
  );

  @override
  Widget build(BuildContext context) {
    final reminder = note.reminder!;
    final now = DateTime.now();
    final tone = overdue
        ? context.colors.error
        : context.colors.onSurfaceVariant;
    return AppCard(
      color: note.color.tone(context),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      onTap: () => context.openNote(note),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Mark done',
            onPressed: () => _complete(context),
            icon: const Icon(Icons.circle_outlined),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Row(
                  spacing: 4,
                  children: [
                    Icon(
                      reminder.repeat == ReminderRepeat.never
                          ? Icons.alarm_rounded
                          : Icons.repeat_rounded,
                      size: 14,
                      color: tone,
                    ),
                    Expanded(
                      child: Text(
                        [
                          Fmt.pattern('EEE d MMM, HH:mm', reminder.at),
                          if (reminder.repeat != ReminderRepeat.never)
                            reminder.repeat.label.toLowerCase(),
                        ].join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(color: tone),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<DateTime>(
            tooltip: 'Snooze',
            icon: const Icon(Icons.snooze_rounded),
            onSelected: (until) => _snooze(context, until),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: now.add(const Duration(hours: 1)),
                child: const Text('In an hour'),
              ),
              PopupMenuItem(
                value: DateTime(now.year, now.month, now.day + 1, 9),
                child: const Text('Tomorrow morning'),
              ),
              PopupMenuItem(
                value: DateTime(now.year, now.month, now.day + 7, 9),
                child: const Text('Next week'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
