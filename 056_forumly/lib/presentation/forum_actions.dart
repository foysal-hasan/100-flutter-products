import 'package:forumly/core/core.dart';

import '../domain/forum.dart';
import '../domain/moderation.dart';
import '../domain/people.dart';
import '../domain/rules.dart';
import 'cubits/settings_cubit.dart';
import 'forum_scope.dart';

/// User actions shared by several screens. Each one that destroys something
/// offers undo.
extension ForumActions on BuildContext {
  CollectionCubit<ForumThread> get _threads => read();
  CollectionCubit<Reply> get _replies => read();
  CollectionCubit<Bond> get _bonds => read();
  CollectionCubit<Report> get _reports => read();

  void voteThread(ForumThread t, int direction) {
    if (isArchived(t, DateTime.now())) {
      return toast('Archived threads are read only');
    }
    _threads.update(t.copyWith(vote: nextVote(t.vote, direction)));
  }

  void toggleSaved(ForumThread t) {
    _threads.update(t.copyWith(saved: !t.saved));
    toast(t.saved ? 'Removed from saved' : 'Saved for later');
  }

  Future<void> toggleJoined(Community c) async {
    final cubit = read<CollectionCubit<Community>>();
    if (!c.joined) {
      cubit.update(c.copyWith(joined: true));
      return toast('Welcome to ${c.name}');
    }
    if (!c.canLeave(meId)) {
      return toast('You own ${c.name}, so you cannot leave it');
    }
    final ask = read<SettingsCubit>().state.confirmBeforeLeaving;
    if (ask &&
        !await confirm(
          title: 'Leave ${c.name}?',
          message: 'Its threads disappear from your feed.',
          action: 'Leave',
        )) {
      return;
    }
    cubit.update(c.copyWith(joined: false));
  }

  void deleteThread(ForumThread t) {
    final cubit = _threads;
    cubit.remove(t.id);
    showUndo(ScaffoldMessenger.of(this), 'Thread deleted', () => cubit.add(t));
  }

  /// Replies others answered keep their place in the conversation.
  void deleteReply(Reply r) {
    final cubit = _replies;
    final keepsPlace = readForum().hasChildren(r.id);
    keepsPlace ? cubit.update(r.copyWith(deleted: true)) : cubit.remove(r.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Reply deleted',
      () => keepsPlace ? cubit.update(r) : cubit.add(r),
    );
  }

  void acceptAnswer(ForumThread t, Reply r) {
    final isAccepted = t.answerId == r.id;
    _threads.update(t.copyWith(answerId: () => isAccepted ? null : r.id));
    toast(isAccepted ? 'Answer unmarked' : 'Answer accepted');
  }

  void setBond(Member member, BondKind kind, {required bool on}) {
    final cubit = _bonds;
    final previous = cubit.items.where((b) => b.memberId == member.id).toList();
    if (on) {
      for (final b in previous) {
        if (bondsReplacedBy(kind).contains(b.kind)) cubit.remove(b.id);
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
          'You will not see their threads or replies, and a follow ends. They are not told.',
      action: 'Block',
    );
    if (confirmed && mounted) setBond(member, BondKind.block, on: true);
  }

  void fileReport(Report report) {
    _reports.add(report);
    toast('Thanks. Moderators will take a look.');
  }

  void togglePinned(ForumThread t) {
    final problem = t.pinned ? null : pinProblem(t, _threads.items);
    if (problem != null) return toast(problem);
    _threads.update(t.copyWith(pinned: !t.pinned));
    toast(t.pinned ? 'Unpinned' : 'Pinned to the top');
  }

  void toggleLocked(ForumThread t) {
    _threads.update(t.copyWith(locked: !t.locked));
    toast(t.locked ? 'Replies are open again' : 'Thread locked');
  }

  /// Settles every report in [item] and takes the post down when [remove].
  void resolveCase(ReportCase item, {required bool remove}) {
    final reports = _reports;
    final threads = _threads;
    final replies = _replies;
    final messenger = ScaffoldMessenger.of(this);
    void setRemoved({required bool removed}) {
      final id = item.first.targetId;
      if (threads.byId(id) case final t?) {
        threads.update(t.copyWith(removed: removed));
      }
      if (replies.byId(id) case final r?) {
        replies.update(r.copyWith(removed: removed));
      }
    }

    final now = DateTime.now();
    final outcome = remove ? ReportStatus.upheld : ReportStatus.dismissed;
    for (final r in item.reports) {
      reports.update(r.resolve(outcome, now));
    }
    if (remove) setRemoved(removed: true);
    showUndo(messenger, remove ? 'Post removed' : 'Post approved', () {
      for (final r in item.reports) {
        reports.update(r);
      }
      if (remove) setRemoved(removed: false);
    });
  }
}
