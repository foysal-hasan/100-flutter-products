import 'package:forumly/core/core.dart';

import '../../domain/forum_view.dart';
import '../../domain/karma.dart';
import '../../domain/moderation.dart';
import '../../domain/people.dart';
import '../forum_actions.dart';
import '../forum_scope.dart';
import '../widgets/activity_list.dart';
import '../widgets/report_sheet.dart';
import 'karma_page.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final isMe = memberId == forum.meId;
    final member = forum.member(memberId);
    if (member == null && !isMe) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_rounded,
          title: 'Member not found',
          message: 'They may have closed their account.',
        ),
      );
    }
    final name = context.nameOf(forum, memberId);
    final blocked = forum.isBlocked(memberId);
    final karma = karmaReport(
      userId: memberId,
      viewerId: forum.meId,
      threads: forum.threads,
      replies: forum.replies,
      now: DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (member != null) _MemberMenu(member: member, forum: forum),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Center(child: Avatar(name, size: 84)),
          const SizedBox(height: Gap.md),
          Text(
            name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            '@${member?.handle ?? handleFor(name)}'
            '${member == null ? '' : ' · Joined ${Fmt.pattern('MMM y', member.joinedAt)}'}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (member != null) ...[
            const SizedBox(height: Gap.md),
            Text(
              member.bio,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
            const SizedBox(height: Gap.lg),
            _FollowButton(member: member, forum: forum),
          ],
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(label: 'Karma', value: Fmt.number(karma.total)),
              ),
              Expanded(
                child: StatTile(label: 'Rank', value: karma.rank.label),
              ),
              Expanded(
                child: StatTile(
                  label: 'Answers',
                  value: '${karma.acceptedAnswers}',
                ),
              ),
            ],
          ),
          if (isMe)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: OutlinedButton(
                onPressed: () => context.push<void>(const KarmaPage()),
                child: const Text('See karma details'),
              ),
            ),
          if (blocked)
            const EmptyState(
              icon: Icons.block_rounded,
              title: 'You blocked this member',
              message:
                  'Their threads and replies stay hidden until you unblock.',
            )
          else
            ActivityList(userId: memberId, forum: forum),
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.member, required this.forum});

  final Member member;
  final ForumView forum;

  @override
  Widget build(BuildContext context) {
    if (forum.isBlocked(member.id)) {
      return OutlinedButton(
        onPressed: () => context.setBond(member, BondKind.block, on: false),
        child: const Text('Unblock'),
      );
    }
    return forum.isFollowing(member.id)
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
  const _MemberMenu({required this.member, required this.forum});

  final Member member;
  final ForumView forum;

  @override
  Widget build(BuildContext context) {
    final isMuted = forum.isMuted(member.id);
    final isBlocked = forum.isBlocked(member.id);
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Member options',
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
        if (!forum.isReported(member.id))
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
