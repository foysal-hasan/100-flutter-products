import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../pages/artist_page.dart';

/// Comments on a work with a field to add one.
class CommentThread extends StatefulWidget {
  const CommentThread({
    super.key,
    required this.gallery,
    required this.artworkId,
  });

  final Gallery gallery;
  final String artworkId;

  @override
  State<CommentThread> createState() => _CommentThreadState();
}

class _CommentThreadState extends State<CommentThread> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    context.read<CollectionCubit<Comment>>().add(
      Comment(
        id: newId(),
        artworkId: widget.artworkId,
        authorId: meId,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    _text.clear();
    FocusScope.of(context).unfocus();
  }

  void _delete(Comment comment) {
    final comments = context.read<CollectionCubit<Comment>>()
      ..remove(comment.id);
    context.undoable('Comment deleted', () => comments.add(comment));
  }

  @override
  Widget build(BuildContext context) {
    final comments = widget.gallery.commentsOn(widget.artworkId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          comments.isEmpty ? 'Comments' : 'Comments (${comments.length})',
        ),
        for (final comment in comments)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () =>
                      context.push<void>(ArtistPage(id: comment.authorId)),
                  child: Avatar(
                    widget.gallery.artistName(comment.authorId),
                    size: 36,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.gallery.artistName(comment.authorId)}, '
                        '${Fmt.ago(comment.createdAt)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(comment.text, style: context.text.bodyLarge),
                    ],
                  ),
                ),
                if (comment.authorId == meId)
                  IconButton(
                    tooltip: 'Delete comment',
                    onPressed: () => _delete(comment),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
              ],
            ),
          ),
        TextField(
          controller: _text,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _send(),
          decoration: InputDecoration(
            hintText: 'Say something kind and specific',
            suffixIcon: IconButton(
              tooltip: 'Send comment',
              onPressed: _send,
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
          ),
        ),
      ],
    );
  }
}
