import 'package:courseway/core/core.dart';

import '../domain/community.dart';
import 'mappers.dart';

Review reviewFromJson(Json json) => Review(
  id: json['id'] as String,
  courseId: json['courseId'] as String,
  author: json['author'] as String,
  rating: readInt(json['rating']),
  text: json['text'] as String,
  at: readTime(json['at']),
);

Json reviewToJson(Review review) => {
  'id': review.id,
  'courseId': review.courseId,
  'author': review.author,
  'rating': review.rating,
  'text': review.text,
  'at': writeTime(review.at),
};

Thread threadFromJson(Json json) => Thread(
  id: json['id'] as String,
  courseId: json['courseId'] as String,
  lessonId: json['lessonId'] as String,
  author: json['author'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  at: readTime(json['at']),
  votes: readInt(json['votes']),
  hasVoted: json['hasVoted'] as bool,
  solvedBy: json['solvedBy'] as String?,
  replies: [
    for (final r in readList(json['replies']))
      Reply(
        id: r['id'] as String,
        author: r['author'] as String,
        text: r['text'] as String,
        at: readTime(r['at']),
        isTeacher: r['isTeacher'] as bool,
      ),
  ],
);

Json threadToJson(Thread thread) => {
  'id': thread.id,
  'courseId': thread.courseId,
  'lessonId': thread.lessonId,
  'author': thread.author,
  'title': thread.title,
  'body': thread.body,
  'at': writeTime(thread.at),
  'votes': thread.votes,
  'hasVoted': thread.hasVoted,
  'solvedBy': thread.solvedBy,
  'replies': [
    for (final r in thread.replies)
      {
        'id': r.id,
        'author': r.author,
        'text': r.text,
        'at': writeTime(r.at),
        'isTeacher': r.isTeacher,
      },
  ],
};
