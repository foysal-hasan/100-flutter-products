import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/club.dart';
import '../../domain/reading_room.dart';
import '../pages/book_page.dart';
import '../pages/library_page.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import 'book_cover.dart';

/// Nominations for the club's next book. Every reader has two votes.
class NextBookVote extends StatelessWidget {
  const NextBookVote({super.key, required this.club, required this.room});

  final Club club;
  final ReadingRoom room;

  Future<void> _nominate(BuildContext context) async {
    final cubit = context.read<CollectionCubit<Nomination>>();
    final book = await context.push<Book>(const LibraryPage(isPicker: true));
    if (book == null || !context.mounted) return;
    final problem = nominationProblem(
      book,
      club,
      room.nominationsOf(club.id),
      room.meId,
    );
    if (problem != null) return context.toast(problem);
    final pitch = await context.sheet<String>((_) => _PitchForm(book: book));
    if (pitch == null) return;
    await cubit.add(
      Nomination(
        id: newId(),
        clubId: club.id,
        bookId: book.id,
        byId: room.meId,
        pitch: pitch,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _start(
    BuildContext context,
    Nomination winner,
    Book book,
  ) async {
    final weeks = await context.sheet<int>((_) => _StartForm(book: book));
    if (weeks != null && context.mounted) {
      context.startBook(club, winner, book, weeks);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = room.nominationsOf(club.id);
    final used = items.where((n) => n.voted).length;
    final top = items.firstOrNull;
    final winner = room.book(top?.bookId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                items.isEmpty
                    ? 'Nothing nominated yet'
                    : '${maxNominationVotes - used} of $maxNominationVotes votes left',
                style: context.text.titleMedium,
              ),
            ),
            if (club.joined)
              TextButton.icon(
                onPressed: () => _nominate(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nominate'),
              ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        if (items.isEmpty)
          const Text('Suggest the book you want to talk about for a month.'),
        for (final (i, n) in items.indexed)
          if (room.book(n.bookId) case final book?)
            _NominationCard(
              rank: i + 1,
              item: n,
              book: book,
              by: context.nameOf(room, n.byId),
              onVote: club.joined ? () => context.vote(n, items) : null,
              onWithdraw: n.byId == room.meId
                  ? () =>
                        context.read<CollectionCubit<Nomination>>().remove(n.id)
                  : null,
            ),
        if (club.hostId == room.meId && top != null && winner != null) ...[
          const SizedBox(height: Gap.sm),
          FilledButton(
            onPressed: () => _start(context, top, winner),
            child: Text(
              'Close the vote and start ${winner.title}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _NominationCard extends StatelessWidget {
  const _NominationCard({
    required this.rank,
    required this.item,
    required this.book,
    required this.by,
    required this.onVote,
    required this.onWithdraw,
  });

  final int rank;
  final Nomination item;
  final Book book;
  final String by;
  final VoidCallback? onVote;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(BookPage(bookId: book.id)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(book: book, width: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: context.text.titleLarge?.copyWith(fontSize: 17),
                ),
                Text(
                  '${book.author} · ${book.pages} pages',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(item.pitch, style: context.text.bodyMedium),
                const SizedBox(height: 4),
                Text('Proposed by $by', style: context.text.labelMedium),
                if (onWithdraw != null)
                  TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: onWithdraw,
                    child: const Text('Withdraw'),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          Column(
            children: [
              IconButton.filledTonal(
                tooltip: item.voted ? 'Take vote back' : 'Vote for this book',
                isSelected: item.voted,
                onPressed: onVote,
                style: IconButton.styleFrom(
                  backgroundColor: item.voted
                      ? context.colors.primary
                      : context.colors.primary.withValues(alpha: 0.1),
                  foregroundColor: item.voted
                      ? context.colors.onPrimary
                      : context.colors.primary,
                ),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
              Text('${item.votes}', style: context.text.titleMedium),
              if (rank == 1)
                Text(
                  'Leads',
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _PitchForm extends StatefulWidget {
  const _PitchForm({required this.book});

  final Book book;

  @override
  State<_PitchForm> createState() => _PitchFormState();
}

class _PitchFormState extends State<_PitchForm> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Why ${widget.book.title}?', style: context.text.headlineSmall),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _text,
        autofocus: true,
        maxLength: 140,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Convince the club'),
      ),
      const SizedBox(height: Gap.md),
      FilledButton(
        onPressed: () => context.pop(_text.text.trim()),
        child: const Text('Nominate'),
      ),
    ],
  );
}

class _StartForm extends StatefulWidget {
  const _StartForm({required this.book});

  final Book book;

  @override
  State<_StartForm> createState() => _StartFormState();
}

class _StartFormState extends State<_StartForm> {
  int _weeks = 4;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Start ${widget.book.title}', style: context.text.headlineSmall),
      const SizedBox(height: Gap.xs),
      const Text('The vote ends and everyone gets a weekly reading plan.'),
      const SizedBox(height: Gap.xl),
      Row(
        children: [
          Expanded(child: Text('Weeks', style: context.text.titleMedium)),
          QuantityStepper(
            value: _weeks,
            max: 12,
            onChanged: (v) => setState(() => _weeks = v),
          ),
        ],
      ),
      const SizedBox(height: Gap.sm),
      Text(
        'About ${(widget.book.pages / _weeks / 7).ceil()} pages a day',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.xl),
      FilledButton(
        onPressed: () => context.pop(_weeks),
        child: const Text('Start reading'),
      ),
    ],
  );
}
