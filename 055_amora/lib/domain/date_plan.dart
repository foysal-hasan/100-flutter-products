import 'package:amora/core/core.dart';

enum DateStatus {
  proposed('Waiting for an answer'),
  accepted('It is a date'),
  declined('Declined'),
  cancelled('Cancelled');

  const DateStatus(this.label);

  final String label;
}

/// The user's private look back at a date.
enum Afterglow {
  again('I would like to see them again'),
  friends('Nice, but as friends'),
  notForMe('Not for me'),
  uneasy('Something felt wrong');

  const Afterglow(this.label);

  final String label;
}

class DatePlan extends Entity {
  const DatePlan({
    required this.id,
    required this.profileId,
    required this.idea,
    required this.place,
    required this.at,
    required this.isMine,
    this.status = DateStatus.proposed,
    this.afterglow,
    this.note = '',
  });

  static const minimumLead = Duration(hours: 2);

  /// When it makes sense to ask how it went.
  static const usualLength = Duration(hours: 2);

  @override
  final String id;
  final String profileId;
  final String idea;
  final String place;
  final DateTime at;

  /// Proposed by the signed-in user.
  final bool isMine;
  final DateStatus status;
  final Afterglow? afterglow;

  /// Private; never shown to the other person.
  final String note;

  bool isOver(DateTime now) => !now.isBefore(at.add(usualLength));

  bool isUpcoming(DateTime now) =>
      !isOver(now) &&
      (status == DateStatus.accepted || status == DateStatus.proposed);

  /// Only the invited side can answer, and only before it starts.
  bool canAnswer(DateTime now) =>
      !isMine && status == DateStatus.proposed && now.isBefore(at);

  bool canCancel(DateTime now) => isUpcoming(now) && now.isBefore(at);

  bool canReflect(DateTime now) =>
      status == DateStatus.accepted && isOver(now) && afterglow == null;

  DatePlan copyWith({DateStatus? status, Afterglow? afterglow, String? note}) =>
      DatePlan(
        id: id,
        profileId: profileId,
        idea: idea,
        place: place,
        at: at,
        isMine: isMine,
        status: status ?? this.status,
        afterglow: afterglow ?? this.afterglow,
        note: note ?? this.note,
      );

  @override
  List<Object?> get props => [
    id,
    profileId,
    idea,
    place,
    at,
    isMine,
    status,
    afterglow,
    note,
  ];
}

/// Explains why a date cannot be proposed, or null when it can.
String? validateDate({
  required String idea,
  required String place,
  required DateTime at,
  required DateTime now,
  required Iterable<DatePlan> plans,
}) {
  if (idea.trim().isEmpty) return 'Say what you want to do';
  if (place.trim().isEmpty) return 'Say where to meet';
  if (at.difference(now) < DatePlan.minimumLead) {
    return 'Pick a time at least two hours from now';
  }
  if (at.difference(now) > const Duration(days: 60)) {
    return 'Pick a day within the next two months';
  }
  final clash = plans.any(
    (p) =>
        p.isUpcoming(now) && p.at.difference(at).abs() < DatePlan.usualLength,
  );
  return clash ? 'You already have a date around that time' : null;
}
