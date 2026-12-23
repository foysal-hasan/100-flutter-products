import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../pages/creator_page.dart';
import '../safety/report_page.dart';
import '../safety/undo_toast.dart';
import 'lookups.dart';
import 'rich_caption.dart';

class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.post,
    required this.comment,
    required this.onReply,
    this.isReply = false,
  });

  final Post post;
  final Comment comment;
  final VoidCallback onReply;
  final bool isReply;

  void _delete(BuildContext context) {
    final cubit = context.read<PostsCubit>();
    final before = post.comments;
    cubit.deleteComment(post.id, comment);
    showUndo(
      ScaffoldMessenger.of(context),
      'Comment deleted',
      () => cubit.restoreComments(post.id, before),
    );
  }

  void _report(BuildContext context) {
    final name = context.nameOf(comment.authorId);
    context.push<void>(
      ReportPage(
        targetId: comment.id,
        targetName: 'Comment by $name',
        quote: comment.text,
        blockId: comment.authorId,
        blockName: name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMine = comment.authorId == me;
    final soft = context.text.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(isReply ? 60 : 16, 8, 4, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: isMine
                ? null
                : () => context.push<void>(CreatorPage(id: comment.authorId)),
            child: Avatar(
              context.nameOf(comment.authorId),
              size: isReply ? 28 : 34,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        context.nameOf(comment.authorId),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    if (comment.authorId == post.authorId) const Pill('Author'),
                    Text(Fmt.ago(comment.at), style: soft),
                  ],
                ),
                const SizedBox(height: 2),
                RichCaption(comment.text, style: context.text.bodyMedium),
                Row(
                  children: [
                    _TextAction('Reply', onReply),
                    if (post.canDeleteComment(comment))
                      _TextAction('Delete', () => _delete(context)),
                    if (!isMine) _TextAction('Report', () => _report(context)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: comment.isLiked ? 'Unlike comment' : 'Like comment',
                visualDensity: VisualDensity.compact,
                onPressed: () => context.read<PostsCubit>().toggleCommentLike(
                  post.id,
                  comment.id,
                ),
                icon: Icon(
                  comment.isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 18,
                  color: comment.isLiked ? context.colors.primary : null,
                ),
              ),
              if (comment.likeCount > 0)
                Text('${comment.likeCount}', style: soft),
            ],
          ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 16, 6),
      child: Text(
        label,
        style: context.text.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}
