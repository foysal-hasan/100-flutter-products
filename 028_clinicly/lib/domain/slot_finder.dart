import 'package:clinicly/core/core.dart';

import 'appointment.dart';
import 'doctor.dart';

/// Time a doctor is not available: other patients, meetings or leave.
class BusyBlock extends Entity {
  const BusyBlock({
    required this.id,
    required this.doctorId,
    required this.start,
    required this.minutes,
  });

  @override
  final String id;
  final String doctorId;
  final DateTime start;
  final int minutes;

  @override
  List<Object?> get props => [id, doctorId, start, minutes];
}

typedef _Span = ({DateTime start, DateTime end});

/// Finds bookable times from working hours, busy blocks and own visits.
class SlotFinder {
  SlotFinder({
    required Iterable<BusyBlock> busy,
    required Iterable<Appointment> appointments,
    required this.now,
  }) {
    for (final block in busy) {
      (_taken[block.doctorId] ??= []).add((
        start: block.start,
        end: block.start.add(Duration(minutes: block.minutes)),
      ));
    }
    for (final visit in appointments) {
      if (visit.isUpcoming(now)) _visits.add(visit);
    }
  }

  /// Shortest notice for a new booking.
  static const notice = Duration(hours: 2);

  /// Days ahead the calendar is open.
  static const horizon = 21;

  final DateTime now;
  final Map<String, List<_Span>> _taken = {};
  final List<Appointment> _visits = [];

  /// Start times on [day] that fit [type]. A patient cannot be in two places,
  /// so their other visits block a time too. [moving] is ignored while it is
  /// being rescheduled.
  List<DateTime> slots(
    Doctor doctor,
    DateTime day, {
    required VisitType type,
    required String patientId,
    Appointment? moving,
  }) {
    final step = type.minutes < 30 ? type.minutes : 30;
    final taken = [
      ...?_taken[doctor.id],
      for (final visit in _visits)
        if (visit.id != moving?.id &&
            (visit.doctorId == doctor.id || visit.patientId == patientId))
          (start: visit.start, end: visit.end),
    ].where((s) => s.start.isSameDay(day)).toList();
    final earliest = now.add(notice);
    return [
      for (final block in doctor.hours)
        if (block.weekday == day.weekday)
          for (
            var minute = block.from;
            minute + type.minutes <= block.to;
            minute += step
          )
            if (DateTime(day.year, day.month, day.day, 0, minute)
                case final start
                when !start.isBefore(earliest) &&
                    !_overlaps(start, type.minutes, taken))
              start,
    ];
  }

  static bool _overlaps(DateTime start, int minutes, List<_Span> taken) {
    final end = start.add(Duration(minutes: minutes));
    return taken.any((t) => start.isBefore(t.end) && end.isAfter(t.start));
  }

  /// First free time inside the open calendar, or null when fully booked.
  DateTime? next(
    Doctor doctor, {
    VisitType type = VisitType.consultation,
    required String patientId,
  }) {
    for (var i = 0; i <= horizon; i++) {
      final free = slots(
        doctor,
        DateTime(now.year, now.month, now.day + i),
        type: type,
        patientId: patientId,
      );
      if (free.isNotEmpty) return free.first;
    }
    return null;
  }

  /// A free time before [visit], when there is one.
  DateTime? earlierThan(Appointment visit, Doctor doctor) {
    for (var i = 0; i <= horizon; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      if (day.isAfter(visit.start)) return null;
      for (final slot in slots(
        doctor,
        day,
        type: visit.type,
        patientId: visit.patientId,
        moving: visit,
      )) {
        if (slot.isBefore(visit.start)) return slot;
      }
    }
    return null;
  }
}
