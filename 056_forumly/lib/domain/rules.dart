import 'forum.dart';

/// Edits this soon after posting do not show an "edited" mark.
const quietEditWindow = Duration(minutes: 5);

/// Threads stop taking replies and votes after this long.
const archiveAfter = Duration(days: 180);

/// Tapping the active direction clears the vote; otherwise it switches.
int nextVote(int current, int tapped) => current == tapped ? 0 : tapped;

bool isArchived(ForumThread thread, DateTime now) =>
    now.difference(thread.createdAt) >= archiveAfter;

/// Null when replies are open, otherwise the reason they are closed.
String? replyProblem(ForumThread thread, DateTime now) {
  if (thread.removed) return 'This thread was removed by moderators.';
  if (thread.locked) return 'Moderators locked this thread.';
  if (isArchived(thread, now)) return 'Archived after six months. Read only.';
  return null;
}

/// The edit mark to store when a post created at [createdAt] changes at [now].
DateTime? editMark(DateTime createdAt, DateTime now) =>
    now.difference(createdAt) < quietEditWindow ? null : now;

String? titleProblem(String? value) {
  final length = (value ?? '').trim().length;
  return length < 8 ? 'Use at least 8 characters' : null;
}

/// Names are unique ignoring case and spacing.
String? communityNameProblem(
  String? value,
  Iterable<Community> existing, {
  String? editingId,
}) {
  final name = (value ?? '').trim();
  if (name.length < 3) return 'Use at least 3 characters';
  if (name.length > 24) return 'Use at most 24 characters';
  String key(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  return existing.any((c) => c.id != editingId && key(c.name) == key(name))
      ? 'A community with this name exists'
      : null;
}

const _stopWords = {
  'the', 'a', 'an', 'is', 'my', 'your', 'you', 'do', 'to', 'of', 'in', //
  'for', 'and', 'or', 'what', 'how', 'why', 'with', 'it', 'on', 'was',
};

Set<String> _words(String text) => text
    .toLowerCase()
    .split(RegExp('[^a-z0-9]+'))
    .where((w) => w.length > 2 && !_stopWords.contains(w))
    .toSet();

/// Existing threads whose titles share enough words with [title], best first.
List<ForumThread> similarThreads(
  String title,
  Iterable<ForumThread> threads, {
  int limit = 3,
}) {
  final words = _words(title);
  if (words.isEmpty) return const [];
  final scored =
      [
          for (final t in threads)
            (thread: t, overlap: _words(t.title).intersection(words).length),
        ].where((s) => s.overlap >= 2 || s.overlap == words.length).toList()
        ..sort((a, b) => b.overlap.compareTo(a.overlap));
  return [for (final s in scored.take(limit)) s.thread];
}
