import 'forum.dart';
import 'moderation.dart';
import 'people.dart';

/// Read-only snapshot of the forum as the signed-in user may see it.
class ForumView {
  ForumView({
    required this.meId,
    required this.communities,
    required this.threads,
    required this.replies,
    required this.members,
    this.bonds = const [],
    this.reports = const [],
  });

  final String meId;
  final List<Community> communities;
  final List<ForumThread> threads;
  final List<Reply> replies;
  final List<Member> members;
  final List<Bond> bonds;
  final List<Report> reports;

  late final _communities = {for (final c in communities) c.id: c};
  late final _threads = {for (final t in threads) t.id: t};
  late final _members = {for (final m in members) m.id: m};
  late final _bonds = {for (final b in bonds) b.id: b};
  late final _replyCounts = () {
    final counts = <String, int>{};
    for (final r in replies) {
      if (!r.isGone && !isBlocked(r.authorId)) {
        counts[r.threadId] = (counts[r.threadId] ?? 0) + 1;
      }
    }
    return counts;
  }();

  /// Posts the user reported stay out of sight unless the report is dismissed.
  late final _reported = {
    for (final r in reports)
      if (r.reporterId == meId && r.status != ReportStatus.dismissed)
        r.targetId,
  };

  Community? community(String? id) => _communities[id];
  ForumThread? thread(String? id) => _threads[id];
  Member? member(String? id) => _members[id];
  Bond? bond(String memberId, BondKind kind) =>
      _bonds['${kind.name}_$memberId'];

  Member? byHandle(String handle) =>
      members.where((m) => m.handle == handle).firstOrNull;

  bool isBlocked(String id) => bond(id, BondKind.block) != null;
  bool isMuted(String id) => bond(id, BondKind.mute) != null;
  bool isFollowing(String id) => bond(id, BondKind.follow) != null;

  /// Muted or blocked: never appears in feeds or the inbox.
  bool isQuiet(String id) => isBlocked(id) || isMuted(id);

  bool isReported(String targetId) => _reported.contains(targetId);

  int replyCount(String threadId) => _replyCounts[threadId] ?? 0;

  bool moderates(String? communityId) =>
      community(communityId)?.isModerator(meId) ?? false;

  bool get moderatesAny => communities.any((c) => c.isModerator(meId));

  /// Threads fit for feeds and search. Removed threads stay visible to nobody
  /// here; their author still finds them on the profile.
  Iterable<ForumThread> get visibleThreads => threads.where(
    (t) => !t.removed && !isQuiet(t.authorId) && !isReported(t.id),
  );

  Iterable<ForumThread> get joinedThreads =>
      visibleThreads.where((t) => community(t.communityId)?.joined ?? false);

  Iterable<ForumThread> get savedThreads =>
      threads.where((t) => t.saved && !t.removed && !isBlocked(t.authorId));

  List<Reply> repliesOf(String threadId) =>
      replies.where((r) => r.threadId == threadId).toList();

  bool hasChildren(String replyId) =>
      replies.any((r) => r.parentId == replyId && !r.isGone);
}
