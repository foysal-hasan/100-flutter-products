import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../../domain/timeline.dart';
import '../cubits/notes_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/note_body.dart';
import '../widgets/writer_tile.dart';

/// A whole thread set as one page, without counts or buttons in the way.
class ReaderPage extends StatelessWidget {
  const ReaderPage({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesCubit>().items;
    context.watch<WritersCubit>();
    final note = notes.where((n) => n.id == noteId).firstOrNull;
    if (note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'This thread was deleted',
        ),
      );
    }
    final chain = unroll(notes, note);
    final first = chain.first;
    final writer = context.writerOf(first.authorId);
    final minutes = readingMinutes(chain);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: first.isBookmarked ? 'Remove bookmark' : 'Bookmark',
            onPressed: () =>
                context.read<NotesCubit>().toggleBookmark(first.id),
            icon: Icon(
              first.isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
        children: [
          Text(
            '${Fmt.date(first.postedAt)}  ·  $minutes min  ·  '
            '${chain.length} parts',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          _Paragraph(first, isLead: true),
          for (final part in chain.skip(1)) _Paragraph(part),
          const Divider(height: 48),
          if (writer != null)
            Transform.translate(
              offset: const Offset(-16, 0),
              child: SizedBox(
                width: double.infinity,
                child: WriterTile(writer),
              ),
            ),
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.note, {this.isLead = false});

  final Note note;
  final bool isLead;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: NoteBody(
      note.body,
      style: isLead
          ? context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w600)
          : context.text.bodyLarge?.copyWith(fontSize: 18),
    ),
  );
}
