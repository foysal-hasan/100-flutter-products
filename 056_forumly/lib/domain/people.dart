import 'package:forumly/core/core.dart';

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

  /// Used for `@mentions`; lower case, without the at sign.
  final String handle;
  final String bio;
  final DateTime joinedAt;

  @override
  List<Object?> get props => [id, name, handle, bio, joinedAt];
}

/// `Alex Morgan` becomes `alexmorgan`.
String handleFor(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

final _mention = RegExp(r'@([a-zA-Z0-9]+)');

/// Lower-case handles mentioned in [text].
Set<String> mentionsIn(String text) => {
  for (final match in _mention.allMatches(text)) match[1]!.toLowerCase(),
};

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
