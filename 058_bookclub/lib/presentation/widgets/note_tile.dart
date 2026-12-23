import 'package:flutter/services.dart';
import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../room_actions.dart';
import 'note_sheet.dart';

class NoteTile extends StatelessWidget {
  const NoteTile({
    super.key,
    required this.note,
    required this.book,
    this.showBook = true,
  });

  final Note note;
  final Book book;
  final bool showBook;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: '"${note.text}" ${book.author}, ${book.title}'),
    );
    if (context.mounted) context.toast('Quote copied');
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 10),
      onTap: () => showNoteSheet(context, book: book, editing: note),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3,
            height: 44,
            margin: const EdgeInsets.only(right: 14, top: 2),
            color: note.isQuote ? book.color : context.colors.outlineVariant,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.text,
                  style: note.isQuote
                      ? context.text.titleLarge?.copyWith(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        )
                      : context.text.bodyLarge,
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  '${showBook ? '${book.title}, ' : ''}page ${note.page} · ${Fmt.dayMonth(note.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Note options',
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              if (note.isQuote)
                PopupMenuItem(
                  value: () => _copy(context),
                  child: const Text('Copy quote'),
                ),
              PopupMenuItem(
                value: () => context.deleteNote(note),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
