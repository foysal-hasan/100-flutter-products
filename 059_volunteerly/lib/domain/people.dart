import 'package:volunteerly/core/core.dart';

import 'opportunity.dart';

class Member extends Entity {
  const Member({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.joinedAt,
  });

  @override
  final String id;
  final String name;

  /// Lower case, without the at sign.
  final String handle;
  final String bio;
  final DateTime joinedAt;

  @override
  List<Object?> get props => [id, name, handle, bio, joinedAt];
}

/// `Alex Morgan` becomes `alexmorgan`.
String handleFor(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

/// How the signed-in user relates to another member.
enum BondKind { mute, block }

class Bond extends Entity {
  const Bond({required this.memberId, required this.kind, required this.since});

  final String memberId;
  final BondKind kind;
  final DateTime since;

  @override
  String get id => '${kind.name}_$memberId';

  @override
  List<Object?> get props => [memberId, kind, since];
}

/// People who volunteer together and share a monthly target.
class Crew extends Entity {
  const Crew({
    required this.id,
    required this.name,
    required this.motto,
    required this.memberIds,
    required this.monthlyGoal,
    this.joined = false,
  });

  @override
  final String id;
  final String name;
  final String motto;

  /// Members other than the signed-in user.
  final List<String> memberIds;
  final int monthlyGoal;
  final bool joined;

  Crew copyWith({bool? joined}) => Crew(
    id: id,
    name: name,
    motto: motto,
    memberIds: memberIds,
    monthlyGoal: monthlyGoal,
    joined: joined ?? this.joined,
  );

  @override
  List<Object?> get props => [id, name, motto, memberIds, monthlyGoal, joined];
}

/// A finished shift of a crew member, with a short message.
class CrewUpdate extends Entity {
  const CrewUpdate({
    required this.id,
    required this.memberId,
    required this.title,
    required this.cause,
    required this.hours,
    required this.at,
    this.message = '',
    this.otherCheers = 0,
    this.cheered = false,
  });

  @override
  final String id;
  final String memberId;
  final String title;
  final Cause cause;
  final double hours;
  final DateTime at;
  final String message;
  final int otherCheers;
  final bool cheered;

  int get cheers => otherCheers + (cheered ? 1 : 0);

  CrewUpdate toggleCheer() => CrewUpdate(
    id: id,
    memberId: memberId,
    title: title,
    cause: cause,
    hours: hours,
    at: at,
    message: message,
    otherCheers: otherCheers,
    cheered: !cheered,
  );

  @override
  List<Object?> get props => [
    id,
    memberId,
    title,
    cause,
    hours,
    at,
    message,
    otherCheers,
    cheered,
  ];
}

/// Somebody's place on a shift the signed-in user organises.
class Signup extends Entity {
  const Signup({
    required this.id,
    required this.opportunityId,
    required this.shiftId,
    required this.memberId,
    this.attended,
  });

  @override
  final String id;
  final String opportunityId;
  final String shiftId;
  final String memberId;

  /// Null until the organiser records it.
  final bool? attended;

  Signup mark({required bool? attended}) => Signup(
    id: id,
    opportunityId: opportunityId,
    shiftId: shiftId,
    memberId: memberId,
    attended: attended,
  );

  @override
  List<Object?> get props => [id, opportunityId, shiftId, memberId, attended];
}

enum ReportReason {
  spam('Spam or advertising', 'Promotion, scams, repeated posts'),
  harassment('Harassment', 'Insults, threats or pile-ons'),
  hate('Hate', 'Attacks on people for who they are'),
  unsafe('Unsafe work', 'Danger, no briefing or missing protection'),
  personal('Personal information', 'Shares private details about someone'),
  other('Something else', 'Tell us what is wrong');

  const ReportReason(this.label, this.hint);

  final String label;
  final String hint;
}

enum ReportTarget { opportunity, update, member }

/// Sent to the safety team. The target is hidden for the reporter at once.
class Report extends Entity {
  const Report({
    required this.id,
    required this.target,
    required this.targetId,
    required this.reason,
    required this.createdAt,
    this.note = '',
  });

  @override
  final String id;
  final ReportTarget target;
  final String targetId;
  final ReportReason reason;
  final String note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, target, targetId, reason, note, createdAt];
}
