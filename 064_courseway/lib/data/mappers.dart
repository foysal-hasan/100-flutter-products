import 'package:courseway/core/core.dart';

import '../domain/course.dart';
import '../domain/enrolment.dart';
import '../domain/note.dart';
import '../domain/profile.dart';
import '../domain/study_log.dart';

export 'community_mapper.dart';

DateTime readTime(Object? value) => DateTime.parse(value! as String).toLocal();
DateTime? readOptionalTime(Object? value) =>
    value == null ? null : readTime(value);
String writeTime(DateTime value) => value.toUtc().toIso8601String();
int readInt(Object? value) => (value! as num).toInt();
List<Json> readList(Object? value) => (value! as List<dynamic>).cast<Json>();
List<String> readStrings(Object? value) =>
    (value! as List<dynamic>).cast<String>();

/// The catalogue is read-only for learners.
Json readOnly(Object _) => throw UnsupportedError('Catalogue content');

QuizItem _quizItem(Json json) => QuizItem(
  question: json['question'] as String,
  options: readStrings(json['options']),
  answer: readInt(json['answer']),
  why: json['why'] as String,
);

Course courseFromJson(Json json) {
  final project = json['project'] as Json;
  return Course(
    id: json['id'] as String,
    title: json['title'] as String,
    teacherId: json['teacherId'] as String,
    category: json['category'] as String,
    level: Level.values.byName(json['level'] as String),
    color: readInt(json['color']),
    about: json['about'] as String,
    outcomes: readStrings(json['outcomes']),
    lessons: [
      for (final l in readList(json['lessons']))
        Lesson(
          id: l['id'] as String,
          title: l['title'] as String,
          minutes: readInt(l['minutes']),
          blocks: [
            for (final b in readList(l['blocks']))
              LessonBlock(
                BlockKind.values.byName(b['kind'] as String),
                b['text'] as String,
              ),
          ],
          check: _quizItem(l['check'] as Json),
        ),
    ],
    quiz: readList(json['quiz']).map(_quizItem).toList(),
    project: ProjectBrief(
      title: project['title'] as String,
      brief: project['brief'] as String,
      rubric: readStrings(project['rubric']),
    ),
    learners: readInt(json['learners']),
    updatedAt: readTime(json['updatedAt']),
  );
}

Teacher teacherFromJson(Json json) => Teacher(
  id: json['id'] as String,
  name: json['name'] as String,
  role: json['role'] as String,
  bio: json['bio'] as String,
);

LearningPath pathFromJson(Json json) => LearningPath(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  color: readInt(json['color']),
  courseIds: readStrings(json['courseIds']),
);

Enrolment enrolmentFromJson(Json json) {
  final project = json['project'] as Json;
  return Enrolment(
    id: json['id'] as String,
    enrolledAt: readTime(json['enrolledAt']),
    completed: {
      for (final MapEntry(:key, :value) in (json['completed'] as Json).entries)
        key: readTime(value),
    },
    attempts: [
      for (final a in readList(json['attempts']))
        QuizAttempt(
          at: readTime(a['at']),
          score: (a['score'] as num).toDouble(),
        ),
    ],
    project: ProjectWork(
      text: project['text'] as String,
      checked: (project['checked'] as List<dynamic>).cast<int>().toSet(),
      submittedAt: readOptionalTime(project['submittedAt']),
    ),
    certifiedAt: readOptionalTime(json['certifiedAt']),
    isFocus: json['isFocus'] as bool? ?? false,
  );
}

Json enrolmentToJson(Enrolment e) => {
  'id': e.id,
  'enrolledAt': writeTime(e.enrolledAt),
  'completed': {
    for (final MapEntry(:key, :value) in e.completed.entries)
      key: writeTime(value),
  },
  'attempts': [
    for (final a in e.attempts) {'at': writeTime(a.at), 'score': a.score},
  ],
  'project': {
    'text': e.project.text,
    'checked': e.project.checked.toList(),
    'submittedAt': e.project.submittedAt == null
        ? null
        : writeTime(e.project.submittedAt!),
  },
  'certifiedAt': e.certifiedAt == null ? null : writeTime(e.certifiedAt!),
  'isFocus': e.isFocus,
};

StudyEntry studyFromJson(Json json) => StudyEntry(
  id: json['id'] as String,
  courseId: json['courseId'] as String,
  lessonId: json['lessonId'] as String,
  at: readTime(json['at']),
  minutes: readInt(json['minutes']),
);

Json studyToJson(StudyEntry entry) => {
  'id': entry.id,
  'courseId': entry.courseId,
  'lessonId': entry.lessonId,
  'at': writeTime(entry.at),
  'minutes': entry.minutes,
};

Note noteFromJson(Json json) => Note(
  id: json['id'] as String,
  courseId: json['courseId'] as String,
  lessonId: json['lessonId'] as String,
  text: json['text'] as String,
  quote: json['quote'] as String? ?? '',
  updatedAt: readTime(json['updatedAt']),
  pinned: json['pinned'] as bool? ?? false,
);

Json noteToJson(Note note) => {
  'id': note.id,
  'courseId': note.courseId,
  'lessonId': note.lessonId,
  'text': note.text,
  'quote': note.quote,
  'updatedAt': writeTime(note.updatedAt),
  'pinned': note.pinned,
};

LearnerProfile profileFromJson(Json json) => LearnerProfile(
  id: json['id'] as String,
  saved: readStrings(json['saved']).toSet(),
  following: readStrings(json['following']).toSet(),
  readNotices: readStrings(json['readNotices']).toSet(),
);

Json profileToJson(LearnerProfile profile) => {
  'id': profile.id,
  'saved': profile.saved.toList(),
  'following': profile.following.toList(),
  'readNotices': profile.readNotices.toList(),
};
