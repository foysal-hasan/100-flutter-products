import 'package:bookclub/core/core.dart';

class Meeting extends Entity {
  const Meeting({
    required this.id,
    required this.clubId,
    required this.title,
    required this.place,
    required this.startsAt,
    required this.createdById,
    this.minutes = 90,
    this.agenda = const [],
    this.guestIds = const [],
    this.otherGoing = 0,
    this.going = false,
    this.cancelled = false,
    this.readTo,
  });

  @override
  final String id;
  final String clubId;
  final String title;
  final String place;
  final DateTime startsAt;
  final String createdById;
  final int minutes;
  final List<String> agenda;

  /// Members with a profile who said yes; [otherGoing] counts everyone.
  final List<String> guestIds;
  final int otherGoing;
  final bool going;
  final bool cancelled;

  /// Page to reach before the meeting.
  final int? readTo;

  DateTime get endsAt => startsAt.add(Duration(minutes: minutes));
  int get attendance => otherGoing + (going ? 1 : 0);

  Meeting copyWith({
    String? title,
    String? place,
    DateTime? startsAt,
    int? minutes,
    List<String>? agenda,
    bool? going,
    bool? cancelled,
    int? Function()? readTo,
  }) => Meeting(
    id: id,
    clubId: clubId,
    title: title ?? this.title,
    place: place ?? this.place,
    startsAt: startsAt ?? this.startsAt,
    createdById: createdById,
    minutes: minutes ?? this.minutes,
    agenda: agenda ?? this.agenda,
    guestIds: guestIds,
    otherGoing: otherGoing,
    going: going ?? this.going,
    cancelled: cancelled ?? this.cancelled,
    readTo: readTo == null ? this.readTo : readTo(),
  );

  @override
  List<Object?> get props => [
    id,
    clubId,
    title,
    place,
    startsAt,
    createdById,
    minutes,
    agenda,
    guestIds,
    otherGoing,
    going,
    cancelled,
    readTo,
  ];
}

/// Meetings that have not ended, in date order.
List<Meeting> upcoming(Iterable<Meeting> meetings, DateTime now) =>
    meetings.where((m) => m.endsAt.isAfter(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

List<Meeting> past(Iterable<Meeting> meetings, DateTime now) =>
    meetings.where((m) => !m.endsAt.isAfter(now)).toList()
      ..sort((a, b) => b.startsAt.compareTo(a.startsAt));

/// A meeting the user attends that overlaps [meeting]. Meetings that only
/// touch end to start do not overlap.
Meeting? clashWith(Meeting meeting, Iterable<Meeting> all) => all
    .where(
      (m) =>
          m.id != meeting.id &&
          m.going &&
          !m.cancelled &&
          m.startsAt.isBefore(meeting.endsAt) &&
          meeting.startsAt.isBefore(m.endsAt),
    )
    .firstOrNull;

String countdown(DateTime start, DateTime now) {
  final days = start.dateOnly.difference(now.dateOnly).inDays;
  if (days < 0) return 'Past';
  if (days == 0) return start.isAfter(now) ? 'Today' : 'Now';
  return days == 1 ? 'Tomorrow' : 'In $days days';
}
