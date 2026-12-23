import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../cubits/notes_cubit.dart';

class BallotView extends StatelessWidget {
  const BallotView(this.note, {super.key});

  final Note note;

  String _timeLeft(DateTime now) {
    final left = note.ballot!.closesAt.difference(now);
    if (left.isNegative) return 'closed';
    if (left.inDays > 0) return '${left.inDays}d left';
    if (left.inHours > 0) return '${left.inHours}h left';
    return '${left.inMinutes + 1}m left';
  }

  @override
  Widget build(BuildContext context) {
    final ballot = note.ballot!;
    final now = DateTime.now();
    final results = ballot.showsResults(now, isAuthor: note.isMine);
    var leader = 0;
    for (var i = 1; i < ballot.options.length; i++) {
      if (ballot.votesFor(i) > ballot.votesFor(leader)) leader = i;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 7,
        children: [
          for (final (i, option) in ballot.options.indexed)
            results
                ? _ResultBar(
                    label: option.label,
                    share: ballot.share(i),
                    isMine: ballot.myVote == i,
                    isLeader: i == leader && ballot.total > 0,
                  )
                : SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(64, 42),
                        alignment: Alignment.centerLeft,
                      ),
                      onPressed: () =>
                          context.read<NotesCubit>().vote(note.id, i),
                      child: Text(option.label),
                    ),
                  ),
          Text(
            '${Fmt.number(ballot.total)} votes  ·  ${_timeLeft(now)}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBar extends StatelessWidget {
  const _ResultBar({
    required this.label,
    required this.share,
    required this.isMine,
    required this.isLeader,
  });

  final String label;
  final double share;
  final bool isMine;
  final bool isLeader;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: context.colors.onSurface.withValues(alpha: 0.05),
          ),
        ),
        Positioned.fill(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: share.clamp(0.0, 1.0),
            child: ColoredBox(
              color:
                  (isLeader
                          ? context.colors.tertiary
                          : context.colors.onSurface)
                      .withValues(alpha: isLeader ? 0.22 : 0.12),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            spacing: 6,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: context.text.bodyMedium?.copyWith(
                    fontWeight: isLeader ? FontWeight.w600 : null,
                  ),
                ),
              ),
              if (isMine)
                const Icon(
                  Icons.check_circle_rounded,
                  semanticLabel: 'Your vote',
                  size: 16,
                ),
              const Spacer(),
              Text(Fmt.percent(share), style: context.text.labelLarge),
            ],
          ),
        ),
      ],
    ),
  );
}
