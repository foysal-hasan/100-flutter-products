import 'package:snapgrid/core/core.dart';

import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../cubits/snap_settings_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/comment_tile.dart';
import '../widgets/lookups.dart';
import '../widgets/post_card.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key, required this.id});

  final String id;

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  Comment? _replyTo;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<PostsCubit>().comment(
      widget.id,
      _input.text,
      replyToId: _replyTo?.id,
    );
    _input.clear();
    setState(() => _replyTo = null);
  }

  void _reply(Comment comment) {
    setState(() => _replyTo = comment);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final post = context.select((PostsCubit c) => c.byId(widget.id));
    context.watch<CreatorsCubit>();
    if (post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.photo_outlined,
          title: 'This post is no longer available',
        ),
      );
    }
    final safety = context.watch<SafetyCubit>();
    final words = context.select((SnapSettingsCubit c) => c.state.hiddenWords);
    final allowed = post.comments
        .where((c) => !safety.isBlocked(c.authorId))
        .toList();
    final shown = withoutHiddenWords(allowed, words);
    final hidden = allowed.length - shown.length;
    final top = shown.where((c) => c.replyToId == null);
    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                PostCard(post, isDetail: true),
                if (post.commentsOff)
                  const _Hint('Comments are off for this post.')
                else if (shown.isEmpty)
                  const _Hint('No comments yet. Say something kind.'),
                if (!post.commentsOff)
                  for (final comment in top) ...[
                    CommentTile(
                      post: post,
                      comment: comment,
                      onReply: () => _reply(comment),
                    ),
                    for (final reply in shown.where(
                      (c) => c.replyToId == comment.id,
                    ))
                      CommentTile(
                        post: post,
                        comment: reply,
                        isReply: true,
                        onReply: () => _reply(reply),
                      ),
                  ],
                if (hidden > 0 && !post.commentsOff)
                  _Hint(
                    hidden == 1
                        ? '1 comment hidden by your word filter'
                        : '$hidden comments hidden by your word filter',
                  ),
              ],
            ),
          ),
          if (!post.commentsOff)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                child: Column(
                  children: [
                    if (_replyTo case final target?)
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                'Reply to ${context.nameOf(target.authorId)}',
                                style: context.text.labelLarge,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cancel reply',
                            onPressed: () => setState(() => _replyTo = null),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    TextField(
                      controller: _input,
                      focusNode: _focus,
                      maxLength: 200,
                      onSubmitted: (_) => _submit(),
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Add a comment',
                        counterText: '',
                        suffixIcon: IconButton(
                          tooltip: 'Post comment',
                          onPressed: _submit,
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Text(
      text,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}
