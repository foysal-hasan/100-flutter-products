import 'package:velour/core/core.dart';

class Stylist extends Entity {
  const Stylist({
    required this.id,
    required this.name,
    required this.speciality,
    required this.bio,
    required this.languages,
    required this.worksOn,
    required this.busyHours,
  });

  @override
  final String id;
  final String name;
  final String speciality;
  final String bio;
  final String languages;

  /// Weekdays, with 1 for Monday.
  final List<int> worksOn;

  /// Start hours already taken by other clients, by weekday.
  final Map<int, List<int>> busyHours;

  @override
  List<Object?> get props => [
    id,
    name,
    speciality,
    bio,
    languages,
    worksOn,
    busyHours,
  ];
}

enum StylingService {
  fitting('Fitting', 'Pins and measurements for one or two pieces', 30),
  edit('Wardrobe edit', 'Bring five pieces, leave with ten outfits', 60),
  occasion('Occasion look', 'One event, dressed from coat to shoes', 90);

  const StylingService(this.label, this.detail, this.minutes);

  final String label;
  final String detail;
  final int minutes;
}

enum MeetingPlace {
  salon('In the salon', '21 Rue des Lilas, Norwick'),
  video('By video', 'A link arrives an hour before');

  const MeetingPlace(this.label, this.detail);

  final String label;
  final String detail;
}

class Appointment extends Entity {
  const Appointment({
    required this.id,
    required this.stylistId,
    required this.service,
    required this.place,
    required this.startsAt,
    this.note = '',
    this.lookId,
    this.cancelledAt,
  });

  static const changeNotice = Duration(hours: 24);

  @override
  final String id;
  final String stylistId;
  final StylingService service;
  final MeetingPlace place;
  final DateTime startsAt;
  final String note;

  /// A look to discuss.
  final String? lookId;
  final DateTime? cancelledAt;

  DateTime get endsAt => startsAt.add(Duration(minutes: service.minutes));

  bool get isCancelled => cancelledAt != null;

  bool isUpcoming(DateTime now) => !isCancelled && endsAt.isAfter(now);

  /// Free changes and cancellation until a day before.
  bool canChange(DateTime now) =>
      isUpcoming(now) && startsAt.difference(now) >= changeNotice;

  Appointment cancelled(DateTime at) => Appointment(
    id: id,
    stylistId: stylistId,
    service: service,
    place: place,
    startsAt: startsAt,
    note: note,
    lookId: lookId,
    cancelledAt: at,
  );

  @override
  List<Object?> get props => [
    id,
    stylistId,
    service,
    place,
    startsAt,
    note,
    lookId,
    cancelledAt,
  ];
}

/// Free start times on [day] for [service], every half hour from 10:00 to
/// 18:00. Skips hours taken by other clients and the client's own bookings,
/// except the one being moved.
List<DateTime> freeSlots({
  required Stylist stylist,
  required DateTime day,
  required StylingService service,
  required List<Appointment> booked,
  required DateTime now,
  String? movingId,
}) {
  if (!stylist.worksOn.contains(day.weekday)) return const [];
  final closing = DateTime(day.year, day.month, day.day, 18);
  final taken = [
    for (final hour in stylist.busyHours[day.weekday] ?? const <int>[])
      (
        DateTime(day.year, day.month, day.day, hour),
        DateTime(day.year, day.month, day.day, hour + 1),
      ),
    for (final appointment in booked)
      if (!appointment.isCancelled && appointment.id != movingId)
        (appointment.startsAt, appointment.endsAt),
  ];
  final slots = <DateTime>[];
  for (var minutes = 600; minutes < 1080; minutes += 30) {
    final start = DateTime(day.year, day.month, day.day, 0, minutes);
    final end = start.add(Duration(minutes: service.minutes));
    if (start.isBefore(now) || end.isAfter(closing)) continue;
    if (taken.any((t) => start.isBefore(t.$2) && end.isAfter(t.$1))) continue;
    slots.add(start);
  }
  return slots;
}
