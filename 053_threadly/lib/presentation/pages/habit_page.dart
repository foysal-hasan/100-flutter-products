import 'dart:math' as math;

import 'package:threadly/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/timeline.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_view.dart';

/// Streak, weekly word count and the notes readers liked most.
class HabitPage extends StatelessWidget {
  const HabitPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Writing habit')),
    body: NotesView(
      builder: (context, notes) {
        final habit = Habit.of(notes, DateTime.now());
        final counts = replyCounts(notes);
        final change = habit.wordsThisWeek - habit.wordsLastWeek;
        return ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.streak == 0
                        ? 'Write today to start a streak'
                        : habit.streak == 1
                        ? 'One day in a row'
                        : '${habit.streak} days in a row',
                    style: context.text.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${habit.wordsThisWeek} words this week, '
                    '${change == 0
                        ? 'same as'
                        : change > 0
                        ? '$change more than'
                        : '${-change} fewer than'} last week.',
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _Heatmap(habit),
                  const SectionHeader('Readers liked most'),
                ],
              ),
            ),
            const Divider(),
            if (habit.best.isEmpty)
              const EmptyState(
                icon: Icons.edit_note_rounded,
                title: 'Nothing written yet',
              ),
            for (final note in habit.best.take(3))
              NoteTile(note: note, replyCount: counts[note.id] ?? 0),
          ],
        );
      },
    ),
  );
}

/// One row per week, Monday to Sunday, shaded by words written.
class _Heatmap extends StatelessWidget {
  const _Heatmap(this.habit);

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final most = habit.words.fold<int>(1, math.max);
    final today = (habit.weeks - 1) * 7 + DateTime.now().weekday - 1;
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 64),
            for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var week = 0; week < habit.weeks; week++)
          Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  week == habit.weeks - 1
                      ? 'This week'
                      : '${habit.weeks - 1 - week}w ago',
                  style: context.text.labelSmall,
                ),
              ),
              for (var day = 0; day < 7; day++)
                Expanded(
                  child: _Cell(
                    words: habit.words[week * 7 + day],
                    share: habit.words[week * 7 + day] / most,
                    isToday: week * 7 + day == today,
                    isFuture: week * 7 + day > today,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.words,
    required this.share,
    required this.isToday,
    required this.isFuture,
  });

  final int words;
  final double share;
  final bool isToday;
  final bool isFuture;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: '$words words',
    child: Container(
      height: 34,
      margin: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: isToday
            ? Border.all(color: context.colors.onSurface, width: 1.5)
            : null,
        color: isFuture
            ? null
            : words == 0
            ? context.colors.onSurface.withValues(alpha: 0.05)
            : context.colors.tertiary.withValues(alpha: 0.22 + share * 0.78),
      ),
      child: words == 0
          ? null
          : Text(
              '$words',
              style: context.text.labelSmall?.copyWith(
                color: share > 0.45 ? Colors.white : context.colors.onSurface,
              ),
            ),
    ),
  );
}
