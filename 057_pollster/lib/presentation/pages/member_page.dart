import 'package:pollster/core/core.dart';

import '../../domain/discover.dart';
import '../../domain/people.dart';
import '../../domain/poll.dart';
import '../../domain/poll_view.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';
import '../widgets/poll_row.dart';
import '../widgets/report_sheet.dart';

class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.memberId});

  final String memberId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPolls();
    final member = view.member(memberId);
    final name = context.nameOf(view, memberId);
    final isBlocked = view.isBlocked(memberId);
    final polls = sortPolls(
      view.polls.where((p) => p.authorId == memberId),
      PollSort.newest,
      DateTime.now(),
    );
    final votes = polls.fold(0, (sum, Poll p) => sum + p.voters);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (member != null) _MemberMenu(member: member, view: view),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            children: [
              Avatar(name, size: 76),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.text.headlineSmall),
                    Text(
                      '@${member?.handle ?? handleFor(name)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (member != null) ...[
            const SizedBox(height: Gap.md),
            Text(member.bio, style: context.text.bodyLarge),
            const SizedBox(height: Gap.xs),
            Text(
              'Asking since ${Fmt.pattern('MMMM y', member.joinedAt)}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.lg),
            _FollowButton(member: member, view: view),
          ],
          if (isBlocked)
            const EmptyState(
              icon: Icons.block_rounded,
              title: 'You blocked this member',
              message: 'Their polls and comments stay hidden.',
            )
          else ...[
            SectionHeader(
              '${polls.length} ${polls.length == 1 ? 'poll' : 'polls'} · ${Fmt.compact(votes)} votes',
            ),
            if (polls.isEmpty) const Text('No polls yet.'),
            for (final p in polls) PollRow(key: ValueKey(p.id), poll: p),
          ],
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.member, required this.view});

  final Member member;
  final PollView view;

  @override
  Widget build(BuildContext context) {
    if (view.isBlocked(member.id)) {
      return OutlinedButton(
        onPressed: () => context.setBond(member, BondKind.block, on: false),
        child: const Text('Unblock'),
      );
    }
    return view.isFollowing(member.id)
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
  const _MemberMenu({required this.member, required this.view});

  final Member member;
  final PollView view;

  @override
  Widget build(BuildContext context) {
    final isMuted = view.isMuted(member.id);
    final isBlocked = view.isBlocked(member.id);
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
        if (!view.isReported(member.id))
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
