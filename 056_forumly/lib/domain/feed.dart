import 'forum.dart';

enum ThreadSort {
  hot('Hot'),
  latest('New'),
  top('Top'),
  discussed('Discussed');

  const ThreadSort(this.label);

  final String label;
}

enum ReplySort {
  best('Best'),
  latest('Newest'),
  oldest('Oldest');

  const ReplySort(this.label);

  final String label;
}

enum Period {
  day('Today', 1),
  week('This week', 7),
  month('This month', 30),
  all('All time', null);

  const Period(this.label, this.days);

  final String label;
  final int? days;

  bool includes(DateTime at, DateTime now) =>
      days == null || now.difference(at) <= Duration(days: days!);
}

/// Score decays with age so fresh threads can overtake old ones.
double hotness(ForumThread thread, DateTime now) =>
    thread.score / (now.difference(thread.createdAt).inMinutes / 60 + 2);

/// Sorted copy of [threads]. With [pinnedFirst], pinned threads lead.
List<ForumThread> sortThreads(
  Iterable<ForumThread> threads,
  ThreadSort sort,
  DateTime now, {
  int Function(String threadId)? replyCount,
  bool pinnedFirst = false,
}) => threads.toList()
  ..sort((a, b) {
    if (pinnedFirst && a.pinned != b.pinned) return a.pinned ? -1 : 1;
    final order = switch (sort) {
      ThreadSort.hot => hotness(b, now).compareTo(hotness(a, now)),
      ThreadSort.latest => 0,
      ThreadSort.top => b.score.compareTo(a.score),
      ThreadSort.discussed => (replyCount?.call(b.id) ?? 0).compareTo(
        replyCount?.call(a.id) ?? 0,
      ),
    };
    return order != 0 ? order : b.createdAt.compareTo(a.createdAt);
  });

/// Search criteria for threads. Every word of [text] has to match.
class ThreadQuery {
  const ThreadQuery({
    this.text = '',
    this.communityId,
    this.flair,
    this.period = Period.all,
    this.unansweredOnly = false,
  });

  final String text;
  final String? communityId;
  final Flair? flair;
  final Period period;

  /// Keeps questions without an accepted answer.
  final bool unansweredOnly;

  int get filterCount => [
    communityId != null,
    flair != null,
    period != Period.all,
    unansweredOnly,
  ].where((on) => on).length;

  bool matches(ForumThread t, DateTime now, {String author = ''}) {
    final haystack = '${t.title} ${t.body} $author'.toLowerCase();
    return text
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .every((word) => haystack.contains(word)) &&
        (communityId == null || t.communityId == communityId) &&
        (flair == null || t.flair == flair) &&
        period.includes(t.createdAt, now) &&
        (!unansweredOnly || (t.flair == Flair.question && t.answerId == null));
  }
}

typedef ReplyNode = ({Reply reply, int depth, int hiddenChildren});

/// Depth-first reply order. An accepted answer leads its siblings; children of
/// [collapsed] replies are counted instead of listed.
List<ReplyNode> flattenReplies(
  List<Reply> replies, {
  ReplySort sort = ReplySort.best,
  String? answerId,
  Set<String> collapsed = const {},
}) {
  final children = <String?, List<Reply>>{};
  for (final r in replies) {
    (children[r.parentId] ??= []).add(r);
  }
  int descendants(String id) => (children[id] ?? const <Reply>[]).fold(
    0,
    (sum, child) => sum + 1 + descendants(child.id),
  );
  final result = <ReplyNode>[];
  void visit(String? parent, int depth) {
    final siblings = [...?children[parent]]
      ..sort((a, b) {
        if (a.id == answerId || b.id == answerId) {
          return a.id == answerId ? -1 : 1;
        }
        return switch (sort) {
          ReplySort.best => b.score.compareTo(a.score),
          ReplySort.latest => b.createdAt.compareTo(a.createdAt),
          ReplySort.oldest => a.createdAt.compareTo(b.createdAt),
        };
      });
    for (final reply in siblings) {
      final isCollapsed = collapsed.contains(reply.id);
      result.add((
        reply: reply,
        depth: depth,
        hiddenChildren: isCollapsed ? descendants(reply.id) : 0,
      ));
      if (!isCollapsed) visit(reply.id, depth + 1);
    }
  }

  visit(null, 0);
  return result;
}
