import 'package:bookclub/core/core.dart';

import '../../domain/club.dart';
import '../../domain/people.dart';
import '../../domain/reading_room.dart';
import '../pages/member_page.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import 'report_sheet.dart';

class PostTile extends StatelessWidget {
  const PostTile({
    super.key,
    required this.post,
    required this.room,
    required this.isCovered,
    required this.onReveal,
    this.isReply = false,
    this.onReply,
  });

  final ClubPost post;
  final ReadingRoom room;
  final bool isReply;

  /// Hides the text behind a spoiler note.
  final bool isCovered;
  final VoidCallback onReveal;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    final name = context.nameOf(room, post.authorId);
    final isMine = post.authorId == room.meId;
    return Padding(
      padding: EdgeInsets.only(left: isReply ? 48 : 0, bottom: Gap.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: isMine
                ? null
                : () => context.push<void>(MemberPage(memberId: post.authorId)),
            child: Avatar(name, size: isReply ? 30 : 38),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: context.text.titleSmall),
                          Text(
                            'Page ${post.page} · ${Fmt.ago(post.createdAt)}',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _PostMenu(post: post, room: room),
                  ],
                ),
                const SizedBox(height: 4),
                if (isCovered)
                  _SpoilerCover(page: post.page, onReveal: onReveal)
                else ...[
                  Text(
                    post.body,
                    style: context.text.bodyLarge?.copyWith(height: 1.45),
                  ),
                  Row(
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.only(right: 12),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => context
                            .read<CollectionCubit<ClubPost>>()
                            .update(post.toggleLike()),
                        icon: Icon(
                          post.liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 17,
                        ),
                        label: Text('${post.likes}'),
                      ),
                      if (onReply != null)
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: onReply,
                          child: const Text('Reply'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpoilerCover extends StatelessWidget {
  const _SpoilerCover({required this.page, required this.onReveal});

  final int page;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Icon(Icons.lock_rounded, size: 18, color: context.colors.primary),
        const SizedBox(width: 10),
        Expanded(child: Text('Opens when you reach page $page')),
        TextButton(onPressed: onReveal, child: const Text('Peek')),
      ],
    ),
  );
}

class _PostMenu extends StatelessWidget {
  const _PostMenu({required this.post, required this.room});

  final ClubPost post;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final member = room.member(post.authorId);
    PopupMenuItem<VoidCallback> item(String label, VoidCallback run) =>
        PopupMenuItem(value: run, child: Text(label));
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Post options',
      icon: const Icon(Icons.more_horiz_rounded, size: 20),
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        if (post.authorId == room.meId)
          item('Delete', () => context.deletePost(post))
        else ...[
          item(
            'Report',
            () => showReportSheet(
              context,
              target: ReportTarget.post,
              targetId: post.id,
            ),
          ),
          if (member != null) ...[
            item(
              'Mute ${member.name}',
              () => context.setBond(member, BondKind.mute, on: true),
            ),
            item('Block ${member.name}', () => context.confirmBlock(member)),
          ],
        ],
      ],
    );
  }
}
