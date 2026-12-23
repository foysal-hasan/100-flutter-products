import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/poll.dart';
import '../../domain/tally.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';
import 'option_row.dart';

/// Collects a vote and turns into live results afterwards.
class BallotBox extends StatefulWidget {
  const BallotBox({
    super.key,
    required this.poll,
    this.showCounts = false,
    this.onVoted,
  });

  final Poll poll;
  final bool showCounts;

  /// Runs after the first vote, not when a vote changes.
  final VoidCallback? onVoted;

  @override
  State<BallotBox> createState() => _BallotBoxState();
}

class _BallotBoxState extends State<BallotBox> {
  /// Picks of a several-answer or ranked ballot that is not sent yet.
  List<int> _draft = const [];
  bool _changing = false;

  bool get _isSingle => widget.poll.type == PollType.single;

  void _tap(int index) {
    final poll = widget.poll;
    if (_isSingle) {
      final isFirst = !poll.hasVoted;
      if (poll.myPicks.contains(index)) return context.withdraw(poll);
      context.vote(poll, [index]);
      if (isFirst) widget.onVoted?.call();
      return;
    }
    if (_draft.contains(index)) {
      setState(() => _draft = [..._draft]..remove(index));
    } else if (_draft.length < pickLimit(poll)) {
      setState(() => _draft = [..._draft, index]);
    } else {
      context.toast('Choose at most ${pickLimit(poll)}');
    }
  }

  void _submit() {
    final isFirst = !widget.poll.hasVoted;
    context.vote(widget.poll, _draft);
    setState(() {
      _draft = const [];
      _changing = false;
    });
    if (isFirst) widget.onVoted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final poll = widget.poll;
    final now = DateTime.now();
    final isOpen = poll.isOpen(now);
    final isVoting = isOpen && !_isSingle && (!poll.hasVoted || _changing);
    final showResults =
        !isVoting && poll.voters > 0 && resultsVisible(poll, now, context.meId);
    final picks = isVoting ? _draft : poll.myPicks;
    final winner = isOpen ? null : poll.leader;
    final isRanked = poll.type == PollType.ranked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, option) in poll.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OptionRow(
              label: option.label,
              color: poll.category.color,
              share: showResults ? poll.shareOf(i) : null,
              votes: widget.showCounts ? poll.votesFor(i) : null,
              chosen: picks.contains(i),
              rank: isRanked && picks.contains(i) ? picks.indexOf(i) + 1 : null,
              isWinner: winner == i,
              onTap: isOpen && (_isSingle || isVoting) ? () => _tap(i) : null,
            ),
          ),
        if (isVoting)
          Row(
            children: [
              Expanded(
                child: Text(
                  isRanked
                      ? _draft.isEmpty
                            ? 'Tap in order, favourite first'
                            : '${_draft.length} of ${poll.options.length} ranked'
                      : 'Pick up to ${poll.maxPicks}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (_changing)
                TextButton(
                  onPressed: () => setState(() {
                    _changing = false;
                    _draft = const [];
                  }),
                  child: const Text('Cancel'),
                ),
              const SizedBox(width: Gap.sm),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(88, 42)),
                onPressed: _draft.isEmpty ? null : _submit,
                child: const Text('Vote'),
              ),
            ],
          )
        else if (poll.hasVoted && isOpen)
          _VotedBar(
            poll: poll,
            onChange: _isSingle
                ? null
                : () => setState(() {
                    _changing = true;
                    _draft = poll.myPicks;
                  }),
          ),
      ],
    );
  }
}

class _VotedBar extends StatelessWidget {
  const _VotedBar({required this.poll, required this.onChange});

  final Poll poll;

  /// Null for one-answer polls, where a tap switches the vote.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          poll.reveal == Reveal.atClose
              ? 'Results open ${Fmt.weekday(poll.endsAt)}'
              : onChange == null
              ? 'Tap another answer to switch'
              : 'Your vote is in',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      if (onChange != null)
        TextButton(onPressed: onChange, child: const Text('Change')),
      TextButton(
        onPressed: () => context.withdraw(poll),
        child: const Text('Withdraw'),
      ),
    ],
  );
}
