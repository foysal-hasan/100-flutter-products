import 'package:meetcircle/core/core.dart';

import 'meetup.dart';
import 'member.dart';
import 'place.dart';

/// Asked to join a private circle.
class JoinRequest extends Equatable {
  const JoinRequest({required this.memberId, required this.at, this.note = ''});

  final String memberId;
  final DateTime at;
  final String note;

  @override
  List<Object?> get props => [memberId, at, note];
}

/// A community that hosts events together.
class Circle extends Entity {
  const Circle({
    required this.id,
    required this.name,
    required this.about,
    required this.category,
    required this.area,
    required this.organizerId,
    this.memberIds = const [],
    this.requests = const [],
    this.isPrivate = false,
    this.question = '',
  });

  @override
  final String id;
  final String name;
  final String about;
  final Category category;
  final Area area;
  final String organizerId;

  /// Everybody, including the organiser.
  final List<String> memberIds;
  final List<JoinRequest> requests;

  /// New members need approval, and events are visible to members only.
  final bool isPrivate;

  /// Asked when someone wants to join a private circle.
  final String question;

  bool get isOrganizer => organizerId == me;
  bool get isMember => memberIds.contains(me);
  bool get isRequested => requests.any((r) => r.memberId == me);

  /// Joins, or files a request when the circle is private.
  Circle join(String memberId, DateTime now, {String note = ''}) {
    if (memberIds.contains(memberId) ||
        requests.any((r) => r.memberId == memberId)) {
      return this;
    }
    return isPrivate
        ? copyWith(
            requests: [
              ...requests,
              JoinRequest(memberId: memberId, at: now, note: note.trim()),
            ],
          )
        : copyWith(memberIds: [...memberIds, memberId]);
  }

  /// Leaves or withdraws a request. The organiser has to stay.
  Circle leave(String memberId) => memberId == organizerId
      ? this
      : copyWith(
          memberIds: memberIds.where((m) => m != memberId).toList(),
          requests: requests.where((r) => r.memberId != memberId).toList(),
        );

  Circle decide(String memberId, {required bool isAccepted}) =>
      requests.every((r) => r.memberId != memberId)
      ? this
      : copyWith(
          requests: requests.where((r) => r.memberId != memberId).toList(),
          memberIds: isAccepted ? [...memberIds, memberId] : memberIds,
        );

  Circle copyWith({
    String? name,
    String? about,
    Category? category,
    Area? area,
    List<String>? memberIds,
    List<JoinRequest>? requests,
    bool? isPrivate,
    String? question,
  }) => Circle(
    id: id,
    name: name ?? this.name,
    about: about ?? this.about,
    category: category ?? this.category,
    area: area ?? this.area,
    organizerId: organizerId,
    memberIds: memberIds ?? this.memberIds,
    requests: requests ?? this.requests,
    isPrivate: isPrivate ?? this.isPrivate,
    question: question ?? this.question,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    about,
    category,
    area,
    organizerId,
    memberIds,
    requests,
    isPrivate,
    question,
  ];
}
