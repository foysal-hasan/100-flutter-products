import 'package:threadly/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/note.dart';
import '../../domain/writer.dart';

class NotesCubit extends CollectionCubit<Note> {
  NotesCubit(super.repository);

  void toggleLike(String id) =>
      _change(id, (n) => n.copyWith(isLiked: !n.isLiked));

  void toggleRepost(String id) =>
      _change(id, (n) => n.copyWith(isReposted: !n.isReposted));

  void toggleBookmark(String id) =>
      _change(id, (n) => n.copyWith(isBookmarked: !n.isBookmarked));

  void vote(String id, int option) => _change(
    id,
    (n) => n.copyWith(ballot: n.ballot?.vote(option, DateTime.now())),
  );

  void edit(String id, String text) =>
      _change(id, (n) => n.edit(text, DateTime.now()));

  void setReplyRule(String id, ReplyRule rule) =>
      _change(id, (n) => n.copyWith(replyRule: rule));

  void toggleHidden(String id) =>
      _change(id, (n) => n.copyWith(isHidden: !n.isHidden));

  /// A profile has one pinned note, so pinning replaces the previous one.
  void togglePin(String id) {
    final note = byId(id);
    if (note == null) return;
    for (final other in items.where((n) => n.isMine && n.isPinned)) {
      if (other.id != id) update(other.copyWith(isPinned: false));
    }
    update(note.copyWith(isPinned: !note.isPinned));
  }

  /// Publishes [parts] as a thread: each part replies to the one before.
  /// Returns the new notes, first part first.
  Future<List<Note>> publish(
    List<String> parts, {
    String? replyToId,
    String? quoteId,
    Ballot? ballot,
    String warning = '',
    ReplyRule replyRule = ReplyRule.everyone,
  }) async {
    final now = DateTime.now();
    final notes = <Note>[];
    for (final (i, part) in parts.map((p) => p.trim()).indexed) {
      notes.add(
        Note(
          id: newId(),
          authorId: me,
          body: part,
          postedAt: now.add(Duration(milliseconds: i)),
          parentId: i == 0 ? replyToId : notes.last.id,
          quoteId: i == 0 ? quoteId : null,
          ballot: i == 0 ? ballot : null,
          warning: i == 0 ? warning.trim() : '',
          replyRule: replyRule,
        ),
      );
    }
    for (final note in notes) {
      await add(note);
    }
    return notes;
  }

  Future<void> removeAll(Iterable<Note> notes) async {
    for (final note in notes.toList()) {
      await remove(note.id);
    }
  }

  Future<void> restoreAll(Iterable<Note> notes) async {
    for (final note in notes) {
      await add(note);
    }
  }

  void _change(String id, Note Function(Note note) change) {
    final note = byId(id);
    if (note != null) update(change(note));
  }
}
