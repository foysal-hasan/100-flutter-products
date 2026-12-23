import 'package:bookclub/core/core.dart';

import '../../domain/people.dart';
import '../../domain/reading_room.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/report_sheet.dart';
import 'club_page.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    final member = room.member(memberId);
    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_rounded,
          title: 'Reader not found',
        ),
      );
    }
    final isBlocked = room.isBlocked(memberId);
    final clubs = room.clubs
        .where((c) => c.memberIds.contains(memberId) || c.hostId == memberId)
        .toList();
    final posts =
        room.posts
            .where(
              (p) =>
                  p.authorId == memberId &&
                  !room.isReported(p.id) &&
                  !p.isSpoilerFor(room.meId, room.pageOf(p.bookId)),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Scaffold(
      appBar: AppBar(
        actions: [
          _MemberMenu(member: member, room: room),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Row(
            children: [
              Avatar(member.name, size: 72),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: context.text.headlineSmall),
                    Text(
                      '@${member.handle}, reading here since ${member.joinedAt.year}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(member.bio, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          _FollowButton(member: member, room: room),
          if (isBlocked)
            const EmptyState(
              icon: Icons.block_rounded,
              title: 'You blocked this reader',
              message: 'Their posts stay hidden in every club.',
            )
          else ...[
            const SectionHeader('Clubs'),
            for (final c in clubs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: room.book(c.bookId) == null
                    ? null
                    : BookCover(book: room.book(c.bookId)!, width: 34),
                title: Text(c.name),
                subtitle: Text(
                  c.hostId == memberId
                      ? 'Host'
                      : c.joined
                      ? 'You are both in this club'
                      : c.genre,
                ),
                onTap: () => context.push<void>(ClubPage(clubId: c.id)),
              ),
            const SectionHeader('Said lately'),
            if (posts.isEmpty) const Text('Nothing you have read up to yet.'),
            for (final p in posts.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: AppCard(
                  onTap: () => context.push<void>(
                    ClubPage(clubId: p.clubId, tab: ClubTab.talk),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.body, style: context.text.bodyLarge),
                      const SizedBox(height: 6),
                      Text(
                        '${room.book(p.bookId)?.title}, page ${p.page} · ${Fmt.ago(p.createdAt)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.member, required this.room});

  final Member member;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    if (room.isBlocked(member.id)) {
      return OutlinedButton(
        onPressed: () => context.setBond(member, BondKind.block, on: false),
        child: const Text('Unblock'),
      );
    }
    return room.isFollowing(member.id)
        ? OutlinedButton.icon(
            onPressed: () =>
                context.setBond(member, BondKind.follow, on: false),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Following'),
          )
        : FilledButton.icon(
            onPressed: () => context.setBond(member, BondKind.follow, on: true),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Follow'),
          );
  }
}

class _MemberMenu extends StatelessWidget {
  const _MemberMenu({required this.member, required this.room});

  final Member member;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final isMuted = room.isMuted(member.id);
    final isBlocked = room.isBlocked(member.id);
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Reader options',
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        if (!isBlocked)
          PopupMenuItem(
            value: () => context.setBond(member, BondKind.mute, on: !isMuted),
            child: Text(isMuted ? 'Unmute' : 'Mute'),
          ),
        PopupMenuItem(
          value: () => isBlocked
              ? context.setBond(member, BondKind.block, on: false)
              : context.confirmBlock(member),
          child: Text(isBlocked ? 'Unblock' : 'Block'),
        ),
        if (!room.isReported(member.id))
          PopupMenuItem(
            value: () => showReportSheet(
              context,
              target: ReportTarget.member,
              targetId: member.id,
            ),
            child: const Text('Report'),
          ),
      ],
    );
  }
}
