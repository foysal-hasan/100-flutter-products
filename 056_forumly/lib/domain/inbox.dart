import 'package:forumly/core/core.dart';

import 'forum_view.dart';
import 'moderation.dart';
import 'people.dart';

enum InboxKind {
  threadReply('replied to your thread', Icons.chat_bubble_rounded),
  replyReply('replied to you', Icons.reply_rounded),
  mention('mentioned you', Icons.alternate_email_rounded),
  accepted('accepted your answer', Icons.check_circle_rounded),
  followedPost('posted a new thread', Icons.campaign_rounded),
  reportResolved('Your report was reviewed', Icons.verified_user_rounded),
  needsReview('needs a moderator', Icons.gavel_rounded);

  const InboxKind(this.label, this.icon);

  final String label;
  final IconData icon;

  bool get isModeration => this == reportResolved || this == needsReview;
}

class InboxItem extends Equatable {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.at,
    required this.preview,
    this.actorId,
    this.threadId,
  });

  final String id;
  final InboxKind kind;
  final DateTime at;
  final String preview;
  final String? actorId;
  final String? threadId;

  /// Whether the badge should count this. New threads are nice to know, not
  /// urgent, and week-old events stop asking for attention.
  bool isPending(Set<String> readIds, DateTime now) =>
      kind != InboxKind.followedPost && isUnread(readIds, now);

  bool isUnread(Set<String> readIds, DateTime now) =>
      !readIds.contains(id) && now.difference(at) < const Duration(days: 7);

  @override
  List<Object?> get props => [id, kind, at, preview, actorId, threadId];
}

/// Everything that happened to the signed-in user, newest first. Nothing from
/// muted or blocked members is included.
List<InboxItem> buildInbox(ForumView forum, {required String myHandle}) {
  final me = forum.meId;
  final items = <InboxItem>[];
  final replies = {for (final r in forum.replies) r.id: r};

  for (final r in forum.replies) {
    final thread = forum.thread(r.threadId);
    if (thread == null || r.isGone) continue;
    if (thread.answerId == r.id && r.authorId == me && thread.authorId != me) {
      if (!forum.isQuiet(thread.authorId)) {
        items.add(
          InboxItem(
            id: 'accepted_${r.id}',
            kind: InboxKind.accepted,
            at: r.createdAt.add(const Duration(minutes: 20)),
            preview: thread.title,
            actorId: thread.authorId,
            threadId: thread.id,
          ),
        );
      }
    }
    if (r.authorId == me || forum.isQuiet(r.authorId)) continue;
    final kind = replies[r.parentId]?.authorId == me
        ? InboxKind.replyReply
        : thread.authorId == me && r.parentId == null
        ? InboxKind.threadReply
        : mentionsIn(r.body).contains(myHandle)
        ? InboxKind.mention
        : null;
    if (kind == null) continue;
    items.add(
      InboxItem(
        id: 'reply_${r.id}',
        kind: kind,
        at: r.createdAt,
        preview: r.body,
        actorId: r.authorId,
        threadId: thread.id,
      ),
    );
  }

  for (final t in forum.threads) {
    final bond = forum.bond(t.authorId, BondKind.follow);
    if (bond == null || t.removed || forum.isQuiet(t.authorId)) continue;
    if (t.createdAt.isBefore(bond.since)) continue;
    items.add(
      InboxItem(
        id: 'post_${t.id}',
        kind: InboxKind.followedPost,
        at: t.createdAt,
        preview: t.title,
        actorId: t.authorId,
        threadId: t.id,
      ),
    );
  }

  for (final r in forum.reports) {
    if (r.reporterId == me && r.resolvedAt != null) {
      items.add(
        InboxItem(
          id: 'report_${r.id}',
          kind: InboxKind.reportResolved,
          at: r.resolvedAt!,
          preview: r.status == ReportStatus.upheld
              ? 'We took action. Thank you for keeping the place friendly.'
              : 'It does not break the rules, so it stays up.',
        ),
      );
    }
  }
  for (final c in moderationQueue(forum.reports, forum.communities, me)) {
    items.add(
      InboxItem(
        id: 'queue_${c.first.target.name}_${c.first.targetId}',
        kind: InboxKind.needsReview,
        at: c.reports.last.createdAt,
        preview:
            '${forum.community(c.first.communityId)?.name}: ${c.first.reason.label.toLowerCase()}',
      ),
    );
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}
