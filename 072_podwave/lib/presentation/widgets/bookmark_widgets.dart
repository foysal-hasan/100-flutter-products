import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/podcast.dart';
import '../listener_context.dart';

class BookmarkTile extends StatelessWidget {
  const BookmarkTile({
    super.key,
    required this.bookmark,
    required this.episode,
    this.showEpisode = false,
  });

  final Bookmark bookmark;
  final Episode episode;
  final bool showEpisode;

  @override
  Widget build(BuildContext context) {
    final chapter = episode.chapterAt(bookmark.position);
    final place = chapter < 0 ? episode.title : episode.chapters[chapter].title;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.sm),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        onTap: () => context.player.play(episode, from: bookmark.position),
        child: Row(
          children: [
            Pill(
              Fmt.clock(bookmark.position),
              icon: Icons.play_arrow_rounded,
              color: context.colors.onSurface,
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bookmark.note.isEmpty ? place : bookmark.note,
                    style: context.text.titleSmall,
                  ),
                  if (showEpisode || bookmark.note.isNotEmpty)
                    Text(
                      showEpisode ? episode.title : place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit bookmark',
              onPressed: () => context.sheet<void>(
                (_) => BookmarkSheet(
                  episode: episode,
                  position: bookmark.position,
                  existing: bookmark,
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saves a moment with an optional note, or edits a saved one.
class BookmarkSheet extends StatefulWidget {
  const BookmarkSheet({
    super.key,
    required this.episode,
    required this.position,
    this.existing,
  });

  final Episode episode;
  final Duration position;
  final Bookmark? existing;

  @override
  State<BookmarkSheet> createState() => _BookmarkSheetState();
}

class _BookmarkSheetState extends State<BookmarkSheet> {
  late final _note = TextEditingController(text: widget.existing?.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final cubit = context.store<Bookmark>();
    final existing = widget.existing;
    if (existing == null) {
      cubit.add(
        Bookmark(
          id: newId(),
          episodeId: widget.episode.id,
          position: widget.position,
          note: _note.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
    } else {
      cubit.update(existing.withNote(_note.text));
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${widget.existing == null ? 'Bookmark' : 'Edit bookmark'} at '
        '${Fmt.clock(widget.position)}',
        style: context.text.titleLarge,
      ),
      Text(
        widget.episode.title,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _note,
        maxLength: 120,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Note (optional)',
          hintText: 'Why is this worth keeping?',
        ),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(onPressed: _save, child: const Text('Save bookmark')),
      if (widget.existing != null)
        TextButton(
          onPressed: () => context
            ..pop<void>()
            ..removeWithUndo(widget.existing!, 'Bookmark removed'),
          child: const Text('Remove'),
        ),
    ],
  );
}
