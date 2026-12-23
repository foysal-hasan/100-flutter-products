import 'package:flutter/services.dart';
import 'package:pollster/core/core.dart';

import '../domain/ballot.dart';
import '../domain/people.dart';
import '../domain/poll.dart';
import '../domain/tally.dart';
import 'cubits/settings_cubit.dart';
import 'poll_scope.dart';

/// User actions shared by several screens.
extension PollActions on BuildContext {
  CollectionCubit<Poll> get _polls => read();
  CollectionCubit<Bond> get _bonds => read();

  void vote(Poll poll, List<int> picks) {
    final now = DateTime.now();
    final problem = ballotProblem(poll, picks, now);
    if (problem != null) return toast(problem);
    HapticFeedback.selectionClick();
    _polls.update(
      castVote(poll, picks, now, age: read<SettingsCubit>().state.age),
    );
  }

  void withdraw(Poll poll) {
    final cubit = _polls;
    cubit.update(withdrawVote(poll, DateTime.now()));
    showUndo(
      ScaffoldMessenger.of(this),
      'Vote withdrawn',
      () => cubit.update(poll),
    );
  }

  void guess(Poll poll, int option) => _polls.update(
    poll.copyWith(myGuess: () => poll.myGuess == option ? null : option),
  );

  void toggleSaved(Poll poll) {
    _polls.update(poll.copyWith(saved: !poll.saved));
    toast(
      poll.saved
          ? 'Removed from saved'
          : 'Saved. We remind you before it closes.',
    );
  }

  Future<void> share(Poll poll) async {
    await Clipboard.setData(
      ClipboardData(
        text: shareText(
          poll,
          showResults: resultsVisible(poll, DateTime.now(), meId),
        ),
      ),
    );
    if (mounted) toast('Copied. Paste it anywhere.');
  }

  void deletePoll(Poll poll) {
    final cubit = _polls;
    cubit.remove(poll.id);
    showUndo(ScaffoldMessenger.of(this), 'Poll deleted', () => cubit.add(poll));
  }

  Future<void> closeNow(Poll poll) async {
    final confirmed = await confirm(
      title: 'Close voting now?',
      message: 'Nobody can vote after this. You cannot reopen the poll.',
      action: 'Close poll',
    );
    if (confirmed && mounted) {
      _polls.update(poll.copyWith(endsAt: DateTime.now()));
    }
  }

  void extend(Poll poll, int days) {
    final end = extendedEnd(poll, days, DateTime.now());
    if (end == null) {
      return toast('A poll can run for $maxRunDays days at most');
    }
    _polls.update(poll.copyWith(endsAt: end));
    toast('Runs until ${Fmt.weekday(end)}');
  }

  void deleteComment(PollComment comment) {
    final cubit = read<CollectionCubit<PollComment>>()..remove(comment.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Comment deleted',
      () => cubit.add(comment),
    );
  }

  void setBond(Member member, BondKind kind, {required bool on}) {
    final cubit = _bonds;
    if (on) {
      for (final b in cubit.items.toList()) {
        if (b.memberId == member.id && bondsReplacedBy(kind).contains(b.kind)) {
          cubit.remove(b.id);
        }
      }
      cubit.add(Bond(memberId: member.id, kind: kind, since: DateTime.now()));
    } else {
      cubit.remove('${kind.name}_${member.id}');
    }
    final name = member.name;
    toast(switch ((kind, on)) {
      (BondKind.follow, true) => 'Following $name',
      (BondKind.follow, false) => 'Unfollowed $name',
      (BondKind.mute, true) => '$name is muted',
      (BondKind.mute, false) => '$name is no longer muted',
      (BondKind.block, true) => '$name is blocked',
      (BondKind.block, false) => '$name is unblocked',
    });
  }

  Future<void> confirmBlock(Member member) async {
    final confirmed = await confirm(
      title: 'Block ${member.name}?',
      message:
          'You will not see their polls or comments, and a follow ends. They are not told.',
      action: 'Block',
    );
    if (confirmed && mounted) setBond(member, BondKind.block, on: true);
  }

  void fileReport(Report report) {
    read<CollectionCubit<Report>>().add(report);
    toast('Thanks. Our safety team will take a look.');
  }
}
