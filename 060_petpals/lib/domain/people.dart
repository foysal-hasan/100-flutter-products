import 'package:petpals/core/core.dart';

import 'pet.dart';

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

enum ReportReason {
  spam('Spam or advertising', 'Promotion, scams, repeated posts'),
  harassment('Harassment', 'Insults, threats or pile-ons'),
  hate('Hate', 'Attacks on people for who they are'),
  cruelty('Animal welfare', 'A pet may be mistreated or in danger'),
  personal('Personal information', 'Shares private details about someone'),
  other('Something else', 'Tell us what is wrong');

  const ReportReason(this.label, this.hint);

  final String label;
  final String hint;
}

enum ReportTarget { alert, sighting, member }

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

/// A lost or found pet in the neighbourhood.
class PetAlert extends Entity {
  const PetAlert({
    required this.id,
    required this.authorId,
    required this.isLost,
    required this.species,
    required this.color,
    required this.title,
    required this.details,
    required this.place,
    required this.distanceKm,
    required this.at,
    this.petId,
    this.resolvedAt,
  });

  @override
  final String id;
  final String authorId;

  /// False when somebody found a pet and looks for its people.
  final bool isLost;

  /// One of the author's own pets, when it is the user's alert.
  final String? petId;
  final Species species;
  final Color color;
  final String title;
  final String details;
  final String place;
  final double distanceKm;

  /// Last seen, or found.
  final DateTime at;
  final DateTime? resolvedAt;

  bool get isActive => resolvedAt == null;

  PetAlert copyWith({
    String? title,
    String? details,
    String? place,
    DateTime? at,
    DateTime? Function()? resolvedAt,
  }) => PetAlert(
    id: id,
    authorId: authorId,
    isLost: isLost,
    petId: petId,
    species: species,
    color: color,
    title: title ?? this.title,
    details: details ?? this.details,
    place: place ?? this.place,
    distanceKm: distanceKm,
    at: at ?? this.at,
    resolvedAt: resolvedAt == null ? this.resolvedAt : resolvedAt(),
  );

  @override
  List<Object?> get props => [
    id,
    authorId,
    isLost,
    petId,
    species,
    color,
    title,
    details,
    place,
    distanceKm,
    at,
    resolvedAt,
  ];
}

/// Somebody saw the pet of an alert, or has a tip.
class Sighting extends Entity {
  const Sighting({
    required this.id,
    required this.alertId,
    required this.authorId,
    required this.text,
    required this.at,
    this.place = '',
  });

  @override
  final String id;
  final String alertId;
  final String authorId;
  final String text;
  final String place;
  final DateTime at;

  @override
  List<Object?> get props => [id, alertId, authorId, text, place, at];
}

/// Text for posters and messages.
String posterText(PetAlert alert, String contact) => [
  alert.isLost ? 'LOST: ${alert.title}' : 'FOUND: ${alert.title}',
  alert.details,
  '${alert.isLost ? 'Last seen' : 'Found'}: ${alert.place}, ${Fmt.weekday(alert.at)} at ${Fmt.time(alert.at)}',
  'Contact: $contact',
].join('\n');
