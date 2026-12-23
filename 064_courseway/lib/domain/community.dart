import 'package:courseway/core/core.dart';

import 'course.dart';
import 'enrolment.dart';

class Review extends Entity {
  const Review({
    required this.id,
    required this.courseId,
    required this.author,
    required this.rating,
    required this.text,
    required this.at,
  });

  @override
  final String id;
  final String courseId;
  final String author;
  final int rating;
  final String text;
  final DateTime at;

  @override
  List<Object?> get props => [id, courseId, author, rating, text, at];
}

/// Average with one decimal, or null without reviews.
double? averageRating(Iterable<Review> reviews) {
  if (reviews.isEmpty) return null;
  final sum = reviews.fold(0, (total, r) => total + r.rating);
  return (sum / reviews.length * 10).round() / 10;
}

/// Reviews open after half of the lessons, so they come from experience.
bool canReview(Course course, Enrolment? enrolment) =>
    enrolment != null && enrolment.progress(course) >= 0.5;

class Reply extends Equatable {
  const Reply({
    required this.id,
    required this.author,
    required this.text,
    required this.at,
    this.isTeacher = false,
  });

  final String id;
  final String author;
  final String text;
  final DateTime at;
  final bool isTeacher;

  @override
  List<Object?> get props => [id, author, text, at, isTeacher];
}

/// A question in the course discussion.
class Thread extends Entity {
  const Thread({
    required this.id,
    required this.courseId,
    required this.author,
    required this.title,
    required this.body,
    required this.at,
    this.lessonId = '',
    this.replies = const [],
    this.votes = 0,
    this.hasVoted = false,
    this.solvedBy,
  });

  @override
  final String id;
  final String courseId;

  /// Empty when it is about the whole course.
  final String lessonId;
  final String author;
  final String title;
  final String body;
  final DateTime at;
  final List<Reply> replies;
  final int votes;

  /// Whether the signed-in learner voted.
  final bool hasVoted;

  /// Reply marked as the answer.
  final String? solvedBy;

  bool get isSolved => solvedBy != null;

  Thread toggleVote() =>
      _with(votes: votes + (hasVoted ? -1 : 1), hasVoted: !hasVoted);

  Thread addReply(Reply reply) => _with(replies: [...replies, reply]);

  /// Deleting the accepted answer reopens the question.
  Thread removeReply(String replyId) => _with(
    replies: replies.where((r) => r.id != replyId).toList(),
    solvedBy: () => solvedBy == replyId ? null : solvedBy,
  );

  Thread markSolved(String? replyId) => _with(solvedBy: () => replyId);

  Thread _with({
    List<Reply>? replies,
    int? votes,
    bool? hasVoted,
    String? Function()? solvedBy,
  }) => Thread(
    id: id,
    courseId: courseId,
    lessonId: lessonId,
    author: author,
    title: title,
    body: body,
    at: at,
    replies: replies ?? this.replies,
    votes: votes ?? this.votes,
    hasVoted: hasVoted ?? this.hasVoted,
    solvedBy: solvedBy == null ? this.solvedBy : solvedBy(),
  );

  @override
  List<Object?> get props => [
    id,
    courseId,
    lessonId,
    author,
    title,
    body,
    at,
    replies,
    votes,
    hasVoted,
    solvedBy,
  ];
}

enum ThreadSort {
  recent('Newest'),
  votes('Most votes'),
  open('Unanswered');

  const ThreadSort(this.label);

  final String label;
}

List<Thread> sortThreads(Iterable<Thread> threads, ThreadSort sort) {
  final list = threads
      .where((t) => sort != ThreadSort.open || !t.isSolved)
      .toList();
  return list..sort(
    (a, b) => sort == ThreadSort.votes && a.votes != b.votes
        ? b.votes.compareTo(a.votes)
        : b.at.compareTo(a.at),
  );
}
