import 'package:courseway/core/core.dart';

/// The learner's lists, stored as a single record.
class LearnerProfile extends Entity {
  const LearnerProfile({
    required this.id,
    this.saved = const {},
    this.following = const {},
    this.readNotices = const {},
  });

  @override
  final String id;

  /// Course ids.
  final Set<String> saved;

  /// Teacher ids.
  final Set<String> following;
  final Set<String> readNotices;

  LearnerProfile toggleSaved(String courseId) =>
      _with(saved: _toggle(saved, courseId));

  LearnerProfile toggleFollow(String teacherId) =>
      _with(following: _toggle(following, teacherId));

  LearnerProfile markRead(Iterable<String> ids) =>
      _with(readNotices: {...readNotices, ...ids});

  static Set<String> _toggle(Set<String> set, String id) =>
      set.contains(id) ? set.difference({id}) : {...set, id};

  LearnerProfile _with({
    Set<String>? saved,
    Set<String>? following,
    Set<String>? readNotices,
  }) => LearnerProfile(
    id: id,
    saved: saved ?? this.saved,
    following: following ?? this.following,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [id, saved, following, readNotices];
}
