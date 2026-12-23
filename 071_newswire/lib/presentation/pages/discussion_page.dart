import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/comment.dart';
import '../reader_context.dart';

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({super.key, required this.articleId});

  final String articleId;

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  CommentSort _sort = CommentSort.top;

  @override
  Widget build(BuildContext context) {
    final article = context.watch<CollectionCubit<Article>>().byId(
      widget.articleId,
    );
    final thread = threadOf(context.all<Comment>(), widget.articleId, _sort);
    final isOpen = article != null && Comment.isOpen(article, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Discussion')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: isOpen
              ? FilledButton.icon(
                  onPressed: () => context.sheet<void>(
                    (_) => CommentSheet(articleId: article.id),
                  ),
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Write a comment'),
                )
              : Text(
                  'This discussion is closed. You can still read and like.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (article != null)
            Text(
              article.headline,
              style: context.text.titleLarge?.copyWith(height: 1.25),
            ),
          const SizedBox(height: Gap.md),
          ChoiceChips<CommentSort>(
            values: CommentSort.values,
            selected: _sort,
            labelOf: (s) => s == CommentSort.top ? 'Most liked' : 'Newest',
            onSelected: (s) => setState(() => _sort = s),
          ),
          if (thread.isEmpty)
            EmptyState(
              icon: Icons.forum_outlined,
              title: 'No comments',
              message: isOpen ? 'Start the conversation.' : null,
            ),
          for (final comment in thread) _CommentTile(comment, canReply: isOpen),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile(this.comment, {required this.canReply});

  final Comment comment;
  final bool canReply;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountCubit>().state.user;
    final isMine = comment.isBy(user?.id);
    final name = isMine ? user!.name : comment.author;
    return Container(
      margin: EdgeInsets.only(left: comment.parentId == null ? 0 : 28),
      padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xs),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(name, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
              ),
              if (isMine) const Pill('You'),
              const SizedBox(width: Gap.sm),
              Text(
                Fmt.ago(comment.at),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Text(
            comment.body,
            style: context.text.bodyLarge?.copyWith(height: 1.45, fontSize: 15),
          ),
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(padding: const EdgeInsets.all(4)),
                onPressed: () =>
                    context.store<Comment>().update(comment.toggleLike()),
                icon: Icon(
                  comment.likedByMe
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_alt_outlined,
                  size: 18,
                ),
                label: Text('${comment.likes}'),
              ),
              if (canReply)
                TextButton(
                  onPressed: () => context.sheet<void>(
                    (_) => CommentSheet(
                      articleId: comment.articleId,
                      replyTo: comment,
                    ),
                  ),
                  child: const Text('Reply'),
                ),
              const Spacer(),
              if (comment.canEdit(user?.id, DateTime.now()))
                IconButton(
                  tooltip: 'Edit comment',
                  onPressed: () => context.sheet<void>(
                    (_) => CommentSheet(
                      articleId: comment.articleId,
                      editing: comment,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              if (isMine)
                IconButton(
                  tooltip: 'Delete comment',
                  onPressed: () =>
                      context.removeWithUndo(comment, 'Comment deleted'),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Writes, replies to or edits a comment.
class CommentSheet extends StatefulWidget {
  const CommentSheet({
    super.key,
    required this.articleId,
    this.replyTo,
    this.editing,
  });

  final String articleId;
  final Comment? replyTo;
  final Comment? editing;

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final _form = GlobalKey<FormState>();
  late final _body = TextEditingController(text: widget.editing?.body);

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<Comment>();
    final user = context.read<AccountCubit>().state.user!;
    final editing = widget.editing;
    final reply = widget.replyTo;
    if (editing != null) {
      cubit.update(editing.withBody(_body.text));
    } else {
      cubit.add(
        Comment(
          id: newId(),
          articleId: widget.articleId,
          authorId: user.id,
          author: user.name,
          at: DateTime.now(),
          body: _body.text.trim(),
          // Threads are one level deep: a reply to a reply joins its parent.
          parentId: reply?.parentId ?? reply?.id,
        ),
      );
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.editing != null
              ? 'Edit comment'
              : widget.replyTo != null
              ? 'Reply to ${widget.replyTo!.author}'
              : 'Write a comment',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _body,
          autofocus: true,
          minLines: 3,
          maxLines: 7,
          maxLength: Comment.maxLength,
          textCapitalization: TextCapitalization.sentences,
          validator: Comment.validate,
          decoration: const InputDecoration(
            hintText: 'Be curious, be kind, stay on topic',
          ),
        ),
        Text(
          'You can edit for ${Comment.editWindow.inMinutes} minutes after posting.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.editing != null ? 'Save changes' : 'Post'),
        ),
      ],
    ),
  );
}
