import 'dart:math' as math;

import 'package:threadly/core/core.dart';

import 'note.dart';
import 'writer.dart';

/// A note in a feed, with the person whose repost brought it there.
class FeedEntry extends Equatable {
  const FeedEntry(this.note, {this.repostedBy, required this.at});

  final Note note;
  final String? repostedBy;

  /// Time used for ordering: the repost when there is one.
  final DateTime at;

  @override
  List<Object?> get props => [note, repostedBy, at];
}

/// Decides which notes reach the signed-in user.
class TimelineRules {
  TimelineRules({
    required Iterable<Writer> writers,
    required this.isBlocked,
    required this.isMuted,
    Iterable<String> mutedWords = const [],
  }) : _writers = {for (final w in writers) w.id: w},
       _muted = [
         for (final word in mutedWords)
           if (word.trim().isNotEmpty)
             RegExp(
               '(^|[^a-z0-9])${RegExp.escape(word.trim().toLowerCase())}'
               r'([^a-z0-9]|$)',
             ),
       ];

  final Map<String, Writer> _writers;
  final bool Function(String id) isBlocked;
  final bool Function(String id) isMuted;
  final List<RegExp> _muted;

  bool isFollowed(String id) => _writers[id]?.isFollowed ?? false;

  bool canSee(Note note) => !isBlocked(note.authorId);

  bool hasMutedWord(Note note) =>
      !note.isMine && _muted.any((w) => w.hasMatch(note.body.toLowerCase()));

  bool _allowed(Note note) =>
      canSee(note) && !isMuted(note.authorId) && !hasMutedWord(note);

  /// Own notes plus those written or reposted by [members], newest first. Each
  /// note appears once, at its most recent moment.
  List<FeedEntry> chronological(Iterable<Note> notes, Set<String> members) {
    final entries = <FeedEntry>[];
    for (final note in notes) {
      if (note.parentId != null || !_allowed(note)) continue;
      final repost =
          note.recentReposts
              .where((r) => members.contains(r.by) && !isMuted(r.by))
              .where((r) => !isBlocked(r.by))
              .toList()
            ..sort((a, b) => b.at.compareTo(a.at));
      if (members.contains(note.authorId)) {
        entries.add(FeedEntry(note, at: note.postedAt));
      } else if (repost.isNotEmpty) {
        entries.add(
          FeedEntry(note, repostedBy: repost.first.by, at: repost.first.at),
        );
      }
    }
    return entries..sort((a, b) => b.at.compareTo(a.at));
  }

  List<FeedEntry> following(Iterable<Note> notes) => chronological(notes, {
    me,
    for (final w in _writers.values)
      if (w.isFollowed) w.id,
  });

  /// Conversation-heavy recent notes first. Replies weigh most, age pulls a
  /// note down, and followed writers get a lift.
  List<FeedEntry> ranked(Iterable<Note> notes, DateTime now) {
    final replies = replyCounts(notes);
    double score(Note n) {
      final hours = math.max(0, now.difference(n.postedAt).inMinutes) / 60;
      final weight =
          1 + n.likeCount + 2 * n.repostCount + 3 * (replies[n.id] ?? 0);
      return weight /
          math.pow(hours + 2, 1.3) *
          (isFollowed(n.authorId) ? 1.5 : 1);
    }

    final chosen =
        notes
            .where((n) => n.parentId == null && !n.isMine && _allowed(n))
            .toList()
          ..sort((a, b) => score(b).compareTo(score(a)));
    return [for (final n in chosen) FeedEntry(n, at: n.postedAt)];
  }
}

/// Number of direct replies per note id.
Map<String, int> replyCounts(Iterable<Note> notes) {
  final counts = <String, int>{};
  for (final note in notes) {
    final parent = note.parentId;
    if (parent != null) counts[parent] = (counts[parent] ?? 0) + 1;
  }
  return counts;
}

/// Direct replies to [id]. The author's own come first, hidden ones last.
List<Note> repliesTo(Iterable<Note> notes, Note parent) =>
    notes.where((n) => n.parentId == parent.id).toList()..sort((a, b) {
      if (a.isHidden != b.isHidden) return a.isHidden ? 1 : -1;
      final own = (b.authorId == parent.authorId ? 1 : 0).compareTo(
        a.authorId == parent.authorId ? 1 : 0,
      );
      return own != 0 ? own : a.postedAt.compareTo(b.postedAt);
    });

/// Notes above [note], from the start of the conversation down.
List<Note> ancestorsOf(Iterable<Note> notes, Note note) {
  final byId = {for (final n in notes) n.id: n};
  final chain = <Note>[];
  final seen = {note.id};
  var current = byId[note.parentId];
  while (current != null && seen.add(current.id)) {
    chain.insert(0, current);
    current = byId[current.parentId];
  }
  return chain;
}

/// [id] plus every reply below it.
Set<String> threadIds(Iterable<Note> notes, String id) {
  final ids = {id};
  var grew = true;
  while (grew) {
    grew = false;
    for (final note in notes) {
      if (ids.contains(note.parentId) && ids.add(note.id)) grew = true;
    }
  }
  return ids;
}

/// The run of notes an author wrote as one piece, whichever part [note] is.
List<Note> unroll(Iterable<Note> notes, Note note) {
  final above = <Note>[];
  for (final ancestor in ancestorsOf(notes, note).reversed) {
    if (ancestor.authorId != note.authorId) break;
    above.insert(0, ancestor);
  }
  final chain = [...above, note];
  while (true) {
    final next = notes
        .where(
          (n) => n.parentId == chain.last.id && n.authorId == note.authorId,
        )
        .toList();
    if (next.isEmpty) return chain;
    next.sort((a, b) => a.postedAt.compareTo(b.postedAt));
    chain.add(next.first);
  }
}

/// Reading time in whole minutes at 220 words a minute, at least one.
int readingMinutes(Iterable<Note> notes) => math.max(
  1,
  (notes.fold<int>(0, (s, n) => s + wordCount(n.body)) / 220).ceil(),
);

int wordCount(String text) =>
    text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
