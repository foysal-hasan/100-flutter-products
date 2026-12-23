import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/reading_room.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/note_sheet.dart';
import '../widgets/note_tile.dart';
import '../widgets/reading_card.dart';
import '../widgets/review_card.dart';
import 'club_page.dart';

class BookPage extends StatelessWidget {
  const BookPage({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    final book = room.book(bookId);
    if (book == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'Book not found',
        ),
      );
    }
    final entry = room.entry(bookId);
    final notes = room.notes.where((n) => n.bookId == bookId).toList()
      ..sort((a, b) => a.page.compareTo(b.page));
    final clubs = room.clubs.where((c) => c.bookId == bookId).toList();
    final sessions = room.sessionsOf(bookId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (entry != null)
            IconButton(
              tooltip: 'Take off shelf',
              onPressed: () => context.removeFromShelf(entry),
              icon: const Icon(Icons.playlist_remove_rounded),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _BookHeader(book: book, entry: entry),
          const SizedBox(height: Gap.lg),
          _StatusButton(book: book, entry: entry),
          if (entry?.status == ShelfStatus.reading) ...[
            const SizedBox(height: Gap.md),
            ReadingCard(book: book, room: room),
          ],
          if (book.blurb.isNotEmpty) ...[
            const SizedBox(height: Gap.xl),
            Text(
              book.blurb,
              style: context.text.bodyLarge?.copyWith(height: 1.55),
            ),
          ],
          if (entry != null && entry.page > 0) ...[
            const SectionHeader('Your review'),
            ReviewCard(book: book, entry: entry),
          ],
          if (entry != null) ...[
            SectionHeader(
              'Journal',
              actionLabel: 'Add',
              onAction: () => showNoteSheet(context, book: book),
            ),
            if (notes.isEmpty)
              Text(
                'Keep the sentences you want to find again.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final n in notes)
              NoteTile(note: n, book: book, showBook: false),
          ],
          if (clubs.isNotEmpty) ...[
            const SectionHeader('Clubs reading this'),
            for (final c in clubs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: c.color,
                  child: const Icon(
                    Icons.groups_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(c.name),
                subtitle: Text('${c.members} readers'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(ClubPage(clubId: c.id)),
              ),
          ],
          if (sessions.isNotEmpty) ...[
            const SectionHeader('Reading log'),
            _SessionLog(sessions: sessions, room: room),
          ],
        ],
      ),
    );
  }
}

class _BookHeader extends StatelessWidget {
  const _BookHeader({required this.book, required this.entry});

  final Book book;
  final ShelfEntry? entry;

  @override
  Widget build(BuildContext context) {
    final rating = book.rating(entry?.rating ?? 0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookCover(book: book, width: 116),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.title, style: context.text.headlineSmall),
              const SizedBox(height: 4),
              Text(book.author, style: context.text.bodyLarge),
              const SizedBox(height: Gap.md),
              Row(
                children: [
                  RatingStars(rating, size: 17),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      rating == 0
                          ? 'Not rated'
                          : '${rating.toStringAsFixed(1)} (${book.ratingCount + ((entry?.rating ?? 0) > 0 ? 1 : 0)})',
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.sm),
              Text(
                '${book.genre}, ${book.year}\n${book.pages} pages',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.book, required this.entry});

  final Book book;
  final ShelfEntry? entry;

  Future<void> _choose(BuildContext context) async {
    final picked = await context.sheet<ShelfStatus>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Where does it stand?', style: context.text.titleLarge),
          const SizedBox(height: Gap.sm),
          for (final s in ShelfStatus.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(s.icon),
              title: Text(s.label),
              trailing: s == entry?.status
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => context.pop(s),
            ),
        ],
      ),
    );
    if (picked == null || picked == entry?.status || !context.mounted) return;
    context.setStatus(book, picked);
  }

  @override
  Widget build(BuildContext context) => entry == null
      ? FilledButton.icon(
          onPressed: () => _choose(context),
          icon: const Icon(Icons.bookmark_add_rounded),
          label: const Text('Put on my shelf'),
        )
      : OutlinedButton.icon(
          onPressed: () => _choose(context),
          icon: Icon(entry!.status.icon),
          label: Text(entry!.status.label),
        );
}

class _SessionLog extends StatelessWidget {
  const _SessionLog({required this.sessions, required this.room});

  final List<ReadingSession> sessions;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final s in sessions.take(8))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                child: Text(
                  Fmt.weekday(s.at),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(child: Text('Pages ${s.fromPage} to ${s.toPage}')),
              Text(
                s.minutes == 0 ? '+${s.pages}' : '${s.minutes} min',
                style: context.text.titleSmall,
              ),
            ],
          ),
        ),
    ],
  );
}
