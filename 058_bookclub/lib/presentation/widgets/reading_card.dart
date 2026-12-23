import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/club.dart';
import '../../domain/progress.dart';
import '../../domain/reading_room.dart';
import '../pages/session_page.dart';
import '../room_actions.dart';
import 'log_page_sheet.dart';

/// Bookmark position with quick logging and the club's pace.
class ReadingCard extends StatelessWidget {
  const ReadingCard({super.key, required this.book, required this.room});

  final Book book;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final page = room.pageOf(book.id);
    final left = book.pages - page;
    final club = room.myClubs.where((c) => c.bookId == book.id).firstOrNull;
    final sessions = room.sessionsOf(book.id);
    final speed = pagesPerHour(sessions);
    final finish = projectedFinish(left, sessions, now);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Page $page', style: context.text.headlineSmall),
              Expanded(
                child: Text(' of ${book.pages}', style: context.text.bodyLarge),
              ),
              Text(
                Fmt.percent(page / book.pages),
                style: context.text.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: page / book.pages,
              minHeight: 8,
              backgroundColor: context.colors.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: Gap.md),
          if (left == 0)
            Text('Finished. Well read!', style: context.text.titleSmall)
          else ...[
            if (club != null && club.plan.isNotEmpty)
              PlanLine(club, page: page),
            if (speed != null || finish != null)
              Text(
                [
                  if (speed != null)
                    '${_hours(left / speed)} left at your pace',
                  if (finish != null) 'done by ${Fmt.dayMonth(finish)}',
                ].join(', '),
                style: muted,
              ),
            const SizedBox(height: Gap.lg),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () =>
                        context.push<void>(SessionPage(bookId: book.id)),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Read now'),
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () => context.logReading(book, page + 10),
                  child: const Text('+10'),
                ),
                IconButton.outlined(
                  tooltip: 'Set page',
                  onPressed: () => showLogPageSheet(context, book),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _hours(double hours) => hours < 1
      ? '${(hours * 60).round()} minutes'
      : 'About ${hours.toStringAsFixed(hours < 10 ? 1 : 0)} hours';
}

/// How the reader stands against the club plan.
class PlanLine extends StatelessWidget {
  const PlanLine(this.club, {super.key, required this.page});

  final Club club;
  final int page;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = planStatus(club.plan, page, now);
    final next = status.next;
    final (icon, tone, text) = switch (status.state) {
      PlanState.behind => (
        Icons.schedule_rounded,
        context.colors.error,
        '${status.pagesOff} pages behind ${club.name}',
      ),
      PlanState.ahead => (
        Icons.trending_up_rounded,
        const Color(0xFF3F7D3A),
        'Ahead of ${club.name}. Next stop: page ${next!.page}',
      ),
      PlanState.onTrack => (
        Icons.flag_rounded,
        context.colors.primary,
        '${dailyTarget(status.pagesOff, next!.due, now)} pages a day to reach page ${next.page} by ${Fmt.weekday(next.due)}',
      ),
      _ => (
        Icons.done_all_rounded,
        const Color(0xFF3F7D3A),
        'You have read the whole plan',
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: tone),
          const SizedBox(width: Gap.sm),
          Expanded(
            child: Text(
              text,
              style: context.text.titleSmall?.copyWith(color: tone),
            ),
          ),
        ],
      ),
    );
  }
}
