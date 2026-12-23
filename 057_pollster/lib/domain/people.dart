import 'package:pollster/core/core.dart';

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
enum BondKind { follow, mute, block }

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

/// The bonds to add and remove when [kind] is switched on for a member.
/// Blocking ends a follow; following ends a mute or block.
Set<BondKind> bondsReplacedBy(BondKind kind) => switch (kind) {
  BondKind.block => {BondKind.follow, BondKind.mute},
  BondKind.follow => {BondKind.block, BondKind.mute},
  BondKind.mute => const {},
};

enum ReportReason {
  spam('Spam or advertising', 'Promotion, scams, repeated posts'),
  harassment('Harassment', 'Insults, threats or pile-ons'),
  hate('Hate', 'Attacks on people for who they are'),
  loaded('Misleading question', 'Answers are rigged or facts are wrong'),
  personal('Personal information', 'Shares private details about someone'),
  other('Something else', 'Tell us what is wrong');

  const ReportReason(this.label, this.hint);

  final String label;
  final String hint;
}

enum ReportTarget { poll, comment, member }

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
