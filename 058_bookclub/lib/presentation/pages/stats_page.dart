import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/people.dart';
import '../../domain/progress.dart';
import '../../domain/reading_room.dart';
import '../cubits/settings_cubit.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import 'book_page.dart';
import 'settings_page.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    if (user == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your year'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ReaderSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<ReadingSession>(
        builder: (context, _) {
          final room = context.watchRoom();
          final settings = context.watch<SettingsCubit>().state;
          final now = DateTime.now();
          final goal = yearGoal(room.shelf, settings.yearGoal, now);
          final finished =
              room
                  .onShelf(ShelfStatus.finished)
                  .where((e) => e.finishedAt != null)
                  .toList()
                ..sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));
          final speed = pagesPerHour(room.sessions);
          final pages = room.sessions.fold(0, (sum, s) => sum + s.pages);
          final minutes = room.sessions.fold(0, (sum, s) => sum + s.minutes);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Row(
                children: [
                  Avatar(user.name, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge,
                        ),
                        Text(
                          '@${handleFor(user.name)}, member of ${room.myClubs.length} clubs',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              _GoalCard(goal: goal, year: now.year),
              const SizedBox(height: Gap.md),
              Row(
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Pages logged',
                      value: Fmt.number(pages),
                    ),
                  ),
                  Expanded(
                    child: StatTile(label: 'Hours', value: '${minutes ~/ 60}'),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Pages an hour',
                      value: speed == null ? '-' : '${speed.round()}',
                    ),
                  ),
                ],
              ),
              const SectionHeader('Last two weeks'),
              _WeekChart(room: room, goal: settings.dailyPages),
              const SectionHeader('Genres on your shelf'),
              _Genres(room: room),
              if (finished.isNotEmpty) const SectionHeader('Finished'),
              for (final e in finished)
                _FinishedRow(book: room.book(e.bookId)!, entry: e),
            ],
          );
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.year});

  final YearGoal goal;
  final int year;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(20),
    child: Row(
      children: [
        ProgressRing(
          value: goal.progress,
          size: 96,
          thickness: 10,
          child: Text('${goal.done}', style: context.text.headlineMedium),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${goal.done} of ${goal.goal} books',
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${goal.summary} in $year',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.room, required this.goal});

  final ReadingRoom room;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final days = recentDays(room.sessions, DateTime.now(), days: 14);
    final reached = days.where((d) => d.pages >= goal).length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BarChart(
            height: 132,
            format: (v) => v == 0 ? '' : '${v.round()}',
            points: [
              for (final d in days)
                ChartPoint(
                  Fmt.pattern('E', d.day).substring(0, 1),
                  d.pages.toDouble(),
                  color: d.pages >= goal
                      ? context.colors.primary
                      : context.colors.tertiary.withValues(alpha: 0.5),
                ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Daily goal of $goal pages reached on $reached days',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Genres extends StatelessWidget {
  const _Genres({required this.room});

  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final e in room.shelf) {
      if (e.status == ShelfStatus.dropped) continue;
      final genre = room.book(e.bookId)?.genre;
      if (genre != null) counts[genre] = (counts[genre] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.firstOrNull?.value ?? 1;
    return Column(
      children: [
        for (final e in sorted)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(width: 84, child: Text(e.key)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      minHeight: 12,
                      value: e.value / top,
                      backgroundColor: context.colors.primary.withValues(
                        alpha: 0.08,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    '${e.value}',
                    textAlign: TextAlign.end,
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FinishedRow extends StatelessWidget {
  const _FinishedRow({required this.book, required this.entry});

  final Book book;
  final ShelfEntry entry;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(BookPage(bookId: book.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          BookCover(book: book, width: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: context.text.titleMedium),
                Text(
                  Fmt.date(entry.finishedAt!),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (entry.rating == 0)
            const Text('Rate it')
          else
            RatingStars(entry.rating.toDouble()),
        ],
      ),
    ),
  );
}
