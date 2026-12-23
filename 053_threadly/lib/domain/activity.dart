import 'package:threadly/core/core.dart';

import 'note.dart';
import 'timeline.dart';
import 'writer.dart';

enum ActivityKind { like, repost, reply, mention, quote, follow }

class ActivityItem extends Equatable {
  const ActivityItem({
    required this.kind,
    required this.actorIds,
    required this.at,
    this.note,
  });

  final ActivityKind kind;

  /// Newest first; several people for grouped likes and reposts.
  final List<String> actorIds;
  final DateTime at;

  /// The liked note, or the reply, mention or quote itself.
  final Note? note;

  @override
  List<Object?> get props => [kind, actorIds, at, note?.id];
}

/// Everything addressed to the signed-in user, newest first.
List<ActivityItem> buildActivity({
  required Iterable<Note> notes,
  required Iterable<Writer> writers,
  required String handle,
  required TimelineRules rules,
}) {
  final byId = {for (final n in notes) n.id: n};
  final items = <ActivityItem>[
    for (final w in writers)
      if (w.followsMeSince case final since? when !rules.isBlocked(w.id))
        ActivityItem(kind: ActivityKind.follow, actorIds: [w.id], at: since),
  ];
  void group(ActivityKind kind, List<Mark> marks, Note note) {
    final shown = marks.where((m) => !rules.isBlocked(m.by)).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    if (shown.isEmpty) return;
    items.add(
      ActivityItem(
        kind: kind,
        actorIds: [for (final m in shown) m.by],
        at: shown.first.at,
        note: note,
      ),
    );
  }

  for (final note in notes) {
    if (note.isMine) {
      group(ActivityKind.like, note.recentLikes, note);
      group(ActivityKind.repost, note.recentReposts, note);
      continue;
    }
    if (!rules.canSee(note) || rules.hasMutedWord(note)) continue;
    final kind = byId[note.parentId]?.isMine ?? false
        ? ActivityKind.reply
        : byId[note.quoteId]?.isMine ?? false
        ? ActivityKind.quote
        : mentionsHandle(note.body, handle)
        ? ActivityKind.mention
        : null;
    if (kind == null) continue;
    items.add(
      ActivityItem(
        kind: kind,
        actorIds: [note.authorId],
        at: note.postedAt,
        note: note,
      ),
    );
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}
