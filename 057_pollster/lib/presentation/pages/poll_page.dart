import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/people.dart';
import '../../domain/poll.dart';
import '../../domain/poll_view.dart';
import '../../domain/tally.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';
import '../widgets/age_breakdown.dart';
import '../widgets/ballot_box.dart';
import '../widgets/comments_section.dart';
import '../widgets/crowd_guess.dart';
import '../widgets/owner_tools.dart';
import '../widgets/report_sheet.dart';
import '../widgets/runoff_card.dart';
import 'compose_poll_page.dart';
import 'member_page.dart';

class PollPage extends StatelessWidget {
  const PollPage({super.key, required this.pollId});

  final String pollId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPolls();
    final poll = view.poll(pollId);
    if (poll == null || view.isReported(pollId)) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.visibility_off_rounded,
          title: poll == null ? 'Poll not found' : 'You reported this poll',
          message: poll == null
              ? 'Its author may have deleted it.'
              : 'It stays hidden for you while we review it.',
        ),
      );
    }
    final now = DateTime.now();
    final isMine = poll.authorId == view.meId;
    final showResults = resultsVisible(poll, now, view.meId) && poll.voters > 0;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: poll.saved ? 'Remove from saved' : 'Save',
            onPressed: () => context.toggleSaved(poll),
            icon: Icon(
              poll.saved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Copy results',
            onPressed: () => context.share(poll),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          _PollMenu(poll: poll, view: view),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _Heading(poll: poll, view: view, now: now),
          const SizedBox(height: Gap.xl),
          BallotBox(poll: poll, showCounts: true),
          const SizedBox(height: Gap.sm),
          CrowdGuess(poll: poll),
          if (isMine) ...[
            const SizedBox(height: Gap.lg),
            OwnerTools(poll: poll),
          ],
          if (showResults) ...[
            if (!poll.isOpen(now) || poll.type != PollType.ranked)
              _Verdict(poll: poll, now: now),
            if (poll.type == PollType.ranked) ...[
              const SectionHeader('How the winner is found'),
              RunoffCard(poll: poll),
            ] else ...[
              const SectionHeader('By age'),
              AgeBreakdown(poll: poll),
            ],
          ],
          CommentsSection(poll: poll, view: view),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.poll, required this.view, required this.now});

  final Poll poll;
  final PollView view;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final author = context.nameOf(view, poll.authorId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            Pill(
              poll.category.label,
              icon: poll.category.icon,
              color: poll.category.color,
            ),
            Pill(poll.type.label, icon: poll.type.icon),
            Pill(
              timeLeft(poll.endsAt, now),
              icon: Icons.schedule_rounded,
              color: poll.isOpen(now)
                  ? const Color(0xFF15803D)
                  : context.colors.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        Text(poll.question, style: context.text.headlineMedium),
        const SizedBox(height: Gap.md),
        InkWell(
          onTap: () => context.push<void>(MemberPage(memberId: poll.authorId)),
          child: Row(
            children: [
              Avatar(author, size: 28),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  '$author · ${Fmt.ago(poll.createdAt)} · ${Fmt.number(poll.voters)} votes',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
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

/// One-sentence reading of the result.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.poll, required this.now});

  final Poll poll;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final leader = poll.leader;
    final isOpen = poll.isOpen(now);
    final gap = Fmt.percent(poll.margin, decimals: poll.margin < 0.1 ? 1 : 0);
    final text = leader == null
        ? 'It is a tie'
        : poll.type == PollType.ranked
        ? '${poll.options[leader].label} won the runoff'
        : '${poll.options[leader].label} ${isOpen ? 'leads' : 'won'} by $gap';
    return Padding(
      padding: const EdgeInsets.only(top: Gap.xl),
      child: Row(
        children: [
          Icon(
            poll.margin < 0.05 && poll.type != PollType.ranked
                ? Icons.balance_rounded
                : Icons.emoji_events_rounded,
            color: context.colors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: context.text.titleLarge)),
        ],
      ),
    );
  }
}

class _PollMenu extends StatelessWidget {
  const _PollMenu({required this.poll, required this.view});

  final Poll poll;
  final PollView view;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await context.confirm(
      title: 'Delete this poll?',
      message: 'Its ${poll.voters} votes go with it.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    context
      ..deletePoll(poll)
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final author = view.member(poll.authorId);
    PopupMenuItem<VoidCallback> item(String label, VoidCallback run) =>
        PopupMenuItem(value: run, child: Text(label));
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Poll options',
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        item(
          'Ask it again',
          () => context.push<void>(ComposePollPage(template: poll)),
        ),
        if (poll.authorId == view.meId)
          item('Delete poll', () => _delete(context))
        else
          item(
            'Report poll',
            () => showReportSheet(
              context,
              target: ReportTarget.poll,
              targetId: poll.id,
            ),
          ),
        if (author != null) ...[
          item(
            '${view.isMuted(author.id) ? 'Unmute' : 'Mute'} ${author.name}',
            () => context.setBond(
              author,
              BondKind.mute,
              on: !view.isMuted(author.id),
            ),
          ),
          if (!view.isBlocked(author.id))
            item('Block ${author.name}', () => context.confirmBlock(author)),
        ],
      ],
    );
  }
}
