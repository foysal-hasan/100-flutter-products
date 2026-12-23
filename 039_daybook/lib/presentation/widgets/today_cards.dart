import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/letter.dart';
import '../../domain/prompts.dart';
import '../../domain/writing_stats.dart';
import '../cubits/draft_cubit.dart';
import '../diary_context.dart';
import '../pages/entry_editor_page.dart';
import '../pages/letters_page.dart';
import '../pages/prompts_page.dart';

/// The last seven days as moods, the streak and today's word goal.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.entries});

  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    final streak = writingStreak(entries, today);
    final goal = context.prefs.dailyWords;
    final words = entriesOn(
      today,
      entries,
    ).fold(0, (sum, e) => sum + e.wordCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 6; i >= 0; i--)
              _DayMark(
                day: DateTime(today.year, today.month, today.day - i),
                entries: entries,
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: 18,
              color: context.colors.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                streak == 0
                    ? 'A new streak starts with one line'
                    : '${countLabel(streak, 'day')} in a row',
                style: context.text.labelLarge,
              ),
            ),
            Text(
              words >= goal ? 'Goal reached' : '$words of $goal words today',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({required this.day, required this.entries});

  final DateTime day;
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final own = entriesOn(day, entries);
    final mood = averageMood(own);
    final isToday = day.isSameDay(DateTime.now());
    return Column(
      spacing: 6,
      children: [
        Text(
          Fmt.pattern('EEE', day),
          style: context.text.labelSmall?.copyWith(
            fontWeight: isToday ? FontWeight.w700 : null,
            color: isToday
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
          ),
        ),
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: own.isEmpty
                ? null
                : mood == null
                ? context.colors.outlineVariant
                : moodColor(mood),
            border: own.isEmpty
                ? Border.all(
                    color: isToday
                        ? context.colors.primary
                        : context.colors.outlineVariant,
                    width: isToday ? 2 : 1,
                  )
                : null,
          ),
          child: own.isEmpty
              ? null
              : Icon(
                  mood == null
                      ? Icons.check_rounded
                      : moodIcons[Mood.values[mood.round() - 1]],
                  size: 22,
                  color: Colors.white,
                ),
        ),
      ],
    );
  }
}

/// Today's question, with a way to skip to another one.
class PromptCard extends StatefulWidget {
  const PromptCard({super.key});

  @override
  State<PromptCard> createState() => _PromptCardState();
}

class _PromptCardState extends State<PromptCard> {
  int _skip = 0;

  @override
  Widget build(BuildContext context) {
    final prompt = promptFor(
      DateTime.now(),
      own: context.watch<CollectionCubit<CustomPrompt>>().state.items,
      skip: _skip,
    );
    return AppCard(
      color: context.colors.primary.withValues(alpha: 0.10),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      onTap: () => context.push<void>(EntryEditorPage(prompt: prompt)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text("Today's prompt", style: context.text.labelMedium),
              ),
              IconButton(
                tooltip: 'Another prompt',
                onPressed: () => setState(() => _skip++),
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(prompt, style: context.text.headlineSmall),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tap to answer',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push<void>(const PromptsPage()),
                child: const Text('All prompts'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Unfinished draft and letters that can be opened today.
class WaitingCards extends StatelessWidget {
  const WaitingCards({super.key});

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<DraftCubit>().state;
    final letters = waitingLetters(
      context.watch<CollectionCubit<Letter>>().state.items,
      DateTime.now(),
    );
    return Column(
      children: [
        if (draft != null)
          _WaitingCard(
            icon: Icons.edit_note_rounded,
            title: 'Continue your draft',
            body: draft.title.isEmpty ? draft.body : draft.title,
            onTap: () => context.push<void>(EntryEditorPage(draft: draft)),
          ),
        if (letters.isNotEmpty)
          _WaitingCard(
            icon: Icons.mark_email_unread_outlined,
            title: letters.length == 1
                ? 'A letter can be opened'
                : '${letters.length} letters can be opened',
            body: letters.first.title,
            onTap: () => context.push<void>(const LettersPage()),
          ),
      ],
    );
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: context.colors.tertiary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                Text(
                  body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
