import 'package:forumly/core/core.dart';

import 'forum.dart';

enum ReportReason {
  spam('Spam or advertising', 'Unwanted promotion, repeated posts, scams'),
  harassment('Harassment', 'Insults, threats or pile-ons'),
  hate('Hate', 'Attacks on people for who they are'),
  misinformation('Misinformation', 'False claims that could cause harm'),
  offTopic('Off topic', 'Breaks a rule of this community'),
  other('Something else', 'Tell the moderators what is wrong');

  const ReportReason(this.label, this.hint);

  final String label;
  final String hint;
}

enum ReportStatus { open, upheld, dismissed }

enum ReportTarget { thread, reply, member }

class Report extends Entity {
  const Report({
    required this.id,
    required this.target,
    required this.targetId,
    required this.reporterId,
    required this.reason,
    required this.createdAt,
    this.communityId,
    this.note = '',
    this.status = ReportStatus.open,
    this.resolvedAt,
  });

  @override
  final String id;
  final ReportTarget target;
  final String targetId;
  final String reporterId;
  final ReportReason reason;
  final DateTime createdAt;

  /// Null for member reports, which go to the site team.
  final String? communityId;
  final String note;
  final ReportStatus status;
  final DateTime? resolvedAt;

  Report resolve(ReportStatus status, DateTime at) => Report(
    id: id,
    target: target,
    targetId: targetId,
    reporterId: reporterId,
    reason: reason,
    createdAt: createdAt,
    communityId: communityId,
    note: note,
    status: status,
    resolvedAt: status == ReportStatus.open ? null : at,
  );

  @override
  List<Object?> get props => [
    id,
    target,
    targetId,
    reporterId,
    reason,
    createdAt,
    communityId,
    note,
    status,
    resolvedAt,
  ];
}

/// All open reports about one post, as moderators see them.
class ReportCase {
  const ReportCase(this.reports);

  final List<Report> reports;

  Report get first => reports.first;

  int get reporters => reports.map((r) => r.reporterId).toSet().length;

  /// Three separate reporters mark a post as urgent.
  bool get isUrgent => reporters >= 3;
}

/// Groups open reports by post for [moderatorId]; urgent and oldest first.
List<ReportCase> moderationQueue(
  List<Report> reports,
  List<Community> communities,
  String moderatorId,
) {
  final own = {
    for (final c in communities)
      if (c.isModerator(moderatorId)) c.id,
  };
  final groups = <String, List<Report>>{};
  for (final r in reports) {
    if (r.status == ReportStatus.open && own.contains(r.communityId)) {
      (groups['${r.target.name}:${r.targetId}'] ??= []).add(r);
    }
  }
  return [for (final group in groups.values) ReportCase(group)]..sort((a, b) {
    if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
    return a.first.createdAt.compareTo(b.first.createdAt);
  });
}

const maxPinned = 2;

/// Null when [thread] may be pinned, otherwise why not.
String? pinProblem(ForumThread thread, Iterable<ForumThread> threads) {
  final pinned = threads.where(
    (t) =>
        t.communityId == thread.communityId &&
        t.pinned &&
        !t.removed &&
        t.id != thread.id,
  );
  return pinned.length >= maxPinned
      ? 'Unpin another thread first. $maxPinned is the limit.'
      : null;
}
