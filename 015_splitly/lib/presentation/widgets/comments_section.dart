import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/people.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import 'common.dart';

/// Conversation about one expense. Long-press removes an own comment.
class CommentsSection extends StatelessWidget {
  const CommentsSection({
    super.key,
    required this.expenseId,
    required this.book,
  });

  final String expenseId;
  final TabBook book;

  Future<void> _delete(BuildContext context, Comment comment) async {
    final cubit = context.read<CollectionCubit<Comment>>();
    if (!await cubit.remove(comment.id) || !context.mounted) return;
    context.undoable('Comment deleted', () => cubit.add(comment));
  }

  @override
  Widget build(BuildContext context) {
    final comments =
        book.comments.where((c) => c.expenseId == expenseId).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Comments'),
        if (comments.isEmpty)
          const Muted('Questions about this expense? Ask here.'),
        for (final c in comments)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PersonAvatar(c.author, book: book, size: 32),
                const SizedBox(width: Gap.sm),
                Expanded(
                  child: Material(
                    color: c.author == me
                        ? context.colors.primary.withValues(alpha: 0.14)
                        : context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onLongPress: c.author == me
                          ? () => _delete(context, c)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Muted(
                              '${book.nameOf(c.author)} · ${Fmt.ago(c.date)}',
                            ),
                            const SizedBox(height: 2),
                            Text(c.text, style: context.text.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Text field pinned below the expense.
class CommentInput extends StatefulWidget {
  const CommentInput({super.key, required this.expenseId});

  final String expenseId;

  @override
  State<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final saved = await context.read<CollectionCubit<Comment>>().add(
      Comment(
        id: newId(),
        expenseId: widget.expenseId,
        author: me,
        text: text,
        date: DateTime.now(),
      ),
    );
    if (saved && mounted) _text.clear();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        12,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('comment'),
              controller: _text,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: const InputDecoration(hintText: 'Add a comment'),
            ),
          ),
          const SizedBox(width: Gap.sm),
          IconButton.filled(
            tooltip: 'Send comment',
            onPressed: _send,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
        ],
      ),
    ),
  );
}
