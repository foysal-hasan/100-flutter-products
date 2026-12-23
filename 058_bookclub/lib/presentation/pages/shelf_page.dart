import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/meeting.dart';
import '../../domain/progress.dart';
import '../../domain/reading_room.dart';
import '../cubits/settings_cubit.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/meeting_tile.dart';
import '../widgets/reading_card.dart';
import 'book_page.dart';
import 'journal_page.dart';
import 'library_page.dart';

/// Home: what to read today.
class ShelfPage extends StatefulWidget {
  const ShelfPage({super.key});

  @override
  State<ShelfPage> createState() => _ShelfPageState();
}

class _ShelfPageState extends State<ShelfPage> {
  String? _selected;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Your shelf'),
      actions: [
        IconButton(
          tooltip: 'Journal',
          onPressed: () => context.push<void>(const JournalPage()),
          icon: const Icon(Icons.format_quote_rounded),
        ),
        IconButton(
          tooltip: 'Find a book',
          onPressed: () => context.push<void>(const LibraryPage()),
          icon: const Icon(Icons.search_rounded),
        ),
        const ThemeToggleButton(),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<ShelfEntry>(
      builder: (context, _) {
        final room = context.watchRoom();
        final reading = [
          for (final e in room.onShelf(ShelfStatus.reading))
            room.book(e.bookId)!,
        ];
        if (room.shelf.isEmpty) {
          return EmptyState(
            icon: Icons.auto_stories_rounded,
            title: 'Your shelf is empty',
            message: 'Pick a book, or join a club and start its current one.',
            actionLabel: 'Find a book',
            onAction: () => context.push<void>(const LibraryPage()),
          );
        }
        final active =
            reading.where((b) => b.id == _selected).firstOrNull ??
            reading.firstOrNull;
        final next = upcoming(
          room.myMeetings.where((m) => !m.cancelled),
          DateTime.now(),
        ).firstOrNull;
        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          children: [
            if (reading.isNotEmpty)
              _ReadingShelf(
                books: reading,
                active: active!,
                onSelected: (b) => setState(() => _selected = b.id),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (active != null) ...[
                    InkWell(
                      onTap: () =>
                          context.push<void>(BookPage(bookId: active.id)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              active.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.headlineSmall,
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    Text(
                      'by ${active.author}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Gap.md),
                    ReadingCard(book: active, room: room),
                    const SizedBox(height: Gap.md),
                  ],
                  _TodayCard(room: room),
                  if (next != null) ...[
                    const SectionHeader('Next meeting'),
                    MeetingTile(
                      meeting: next,
                      clubName: room.club(next.clubId)?.name,
                    ),
                  ],
                ],
              ),
            ),
            for (final status in const [
              ShelfStatus.want,
              ShelfStatus.finished,
              ShelfStatus.dropped,
            ])
              _BookRow(room: room, status: status),
          ],
        );
      },
    ),
  );
}

class _ReadingShelf extends StatelessWidget {
  const _ReadingShelf({
    required this.books,
    required this.active,
    required this.onSelected,
  });

  final List<Book> books;
  final Book active;
  final ValueChanged<Book> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 206,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: books.length,
          separatorBuilder: (_, _) => const SizedBox(width: 20),
          itemBuilder: (_, i) => Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () => onSelected(books[i]),
              child: AnimatedScale(
                scale: books[i].id == active.id ? 1 : 0.86,
                alignment: Alignment.bottomCenter,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: BookCover(book: books[i], width: 132),
              ),
            ),
          ),
        ),
      ),
      const ShelfBoard(),
    ],
  );
}

/// Pages read today against the daily goal, with the streak.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.room});

  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final goal = context.select((SettingsCubit c) => c.state.dailyPages);
    final now = DateTime.now();
    final today = pagesByDay(room.sessions)[now.dateOnly] ?? 0;
    final streak = readingStreak(room.sessions, now);
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            value: goal == 0 ? 0 : today / goal,
            size: 52,
            thickness: 6,
            child: Text('$today', style: context.text.titleMedium),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  today >= goal
                      ? 'Daily goal reached'
                      : '${goal - today} pages to today\'s goal',
                  style: context.text.titleMedium,
                ),
                Text(
                  streak == 0
                      ? 'A few pages start a new streak'
                      : '$streak ${streak == 1 ? 'day' : 'days'} in a row',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (streak > 0)
            const Icon(
              Icons.local_fire_department_rounded,
              color: Color(0xFFC2410C),
            ),
        ],
      ),
    );
  }
}

class _BookRow extends StatelessWidget {
  const _BookRow({required this.room, required this.status});

  final ReadingRoom room;
  final ShelfStatus status;

  @override
  Widget build(BuildContext context) {
    final entries = room.onShelf(status)
      ..sort(
        (a, b) =>
            (b.finishedAt ?? b.addedAt).compareTo(a.finishedAt ?? a.addedAt),
      );
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader('${status.label} (${entries.length})'),
        ),
        SizedBox(
          height: 152,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final book = room.book(entries[i].bookId)!;
              return GestureDetector(
                onTap: () => context.push<void>(BookPage(bookId: book.id)),
                child: Column(
                  children: [
                    BookCover(book: book, width: 82),
                    const SizedBox(height: 7),
                    if (entries[i].rating > 0)
                      RatingStars(entries[i].rating.toDouble(), size: 13)
                    else
                      Text(
                        '${book.pages} pages',
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
