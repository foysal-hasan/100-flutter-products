import 'package:snapgrid/core/core.dart';

import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../pages/post_form_page.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/undo_toast.dart';
import 'album_picker.dart';
import 'lookups.dart';

/// Blocks a creator and ends any follow in both directions.
Future<void> blockCreator(BuildContext context, String id) async {
  final creators = context.read<CreatorsCubit>();
  final creator = creators.byId(id);
  if (creator == null) return;
  if (await confirmBlock(context, id, creator.name)) {
    await creators.update(creator.severed());
  }
}

Future<void> showPostMenu(BuildContext context, Post post) async {
  final cubit = context.read<PostsCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final author = context.nameOf(post.authorId);
  final actions = <(IconData, String, VoidCallback)>[
    (
      Icons.bookmarks_outlined,
      'Save to album',
      () => showAlbumPicker(context, post.id),
    ),
    if (post.isMine) ...[
      (
        Icons.edit_outlined,
        'Edit',
        () => context.push<void>(PostFormPage(post: post)),
      ),
      (
        Icons.push_pin_outlined,
        post.isPinned ? 'Unpin from profile' : 'Pin to profile',
        () {
          if (!cubit.togglePin(post.id)) {
            context.toast('You can pin up to ${Post.maxPinned} posts');
          }
        },
      ),
      (
        Icons.comments_disabled_outlined,
        post.commentsOff ? 'Turn on comments' : 'Turn off comments',
        () => cubit.toggleComments(post.id),
      ),
      (
        Icons.archive_outlined,
        post.isArchived ? 'Show on profile' : 'Archive',
        () {
          cubit.setArchived(post.id, value: !post.isArchived);
          showUndo(
            messenger,
            post.isArchived ? 'Back on your profile' : 'Moved to archive',
            () => cubit.update(post),
          );
        },
      ),
      (
        Icons.delete_outline_rounded,
        'Delete',
        () async {
          await cubit.remove(post.id);
          showUndo(messenger, 'Post deleted', () => cubit.add(post));
        },
      ),
    ] else ...[
      (
        Icons.volume_off_outlined,
        'Mute $author',
        () => showMuteSheet(context, post.authorId, author),
      ),
      (
        Icons.flag_outlined,
        'Report',
        () => context.push<void>(
          ReportPage(
            targetId: post.id,
            targetName: 'Post by $author',
            quote: post.caption,
            blockId: post.authorId,
            blockName: author,
          ),
        ),
      ),
      (
        Icons.block_rounded,
        'Block $author',
        () => blockCreator(context, post.authorId),
      ),
    ],
  ];
  final run = await context.sheet<VoidCallback>(
    (sheet) => Column(
      children: [
        for (final (icon, label, action) in actions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon),
            title: Text(label),
            onTap: () => sheet.pop(action),
          ),
      ],
    ),
  );
  if (context.mounted) run?.call();
}
