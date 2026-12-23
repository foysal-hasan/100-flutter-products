import 'package:clinicly/core/core.dart';

import 'appointment.dart';
import 'billing.dart';
import 'doctor.dart';
import 'record.dart';
import 'slot_finder.dart';

enum NoticeKind { reminder, checkIn, earlier, bill, record, review }

class Notice extends Equatable {
  const Notice({
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.targetId,
  });

  final NoticeKind kind;
  final String title;
  final String body;
  final DateTime at;

  /// Appointment, bill or record id, depending on [kind].
  final String targetId;

  @override
  List<Object?> get props => [kind, title, body, at, targetId];
}

/// What needs the patient's attention, most recent first.
List<Notice> buildNotices({
  required List<Appointment> appointments,
  required List<Doctor> doctors,
  required List<Bill> bills,
  required List<MedicalRecord> records,
  required List<Review> reviews,
  required SlotFinder finder,
  required int reminderHours,
}) {
  final now = finder.now;
  final byId = {for (final d in doctors) d.id: d};
  final notices = <Notice>[];
  void add(
    NoticeKind kind,
    String title,
    String body,
    DateTime at,
    String targetId,
  ) => notices.add(
    Notice(kind: kind, title: title, body: body, at: at, targetId: targetId),
  );
  for (final visit in appointments) {
    final doctor = byId[visit.doctorId];
    if (doctor == null) continue;
    final when = '${Fmt.weekday(visit.start)} at ${Fmt.time(visit.start)}';
    final until = visit.start.difference(now);
    if (visit.isUpcoming(now)) {
      if (until <= Duration(hours: reminderHours)) {
        add(
          NoticeKind.reminder,
          'Visit with ${doctor.name}',
          when,
          visit.start.subtract(Duration(hours: reminderHours)),
          visit.id,
        );
      }
      if (visit.canCheckIn(now)) {
        add(
          NoticeKind.checkIn,
          'Check-in is open',
          '${doctor.name}, $when',
          visit.start.subtract(const Duration(days: 3)),
          visit.id,
        );
      }
      if (visit.wantsEarlier && visit.canReschedule(now)) {
        final slot = finder.earlierThan(visit, doctor);
        if (slot != null) {
          add(
            NoticeKind.earlier,
            'Earlier time with ${doctor.name}',
            '${Fmt.weekday(slot)} at ${Fmt.time(slot)} is free',
            now,
            visit.id,
          );
        }
      }
    } else if (visit.statusAt(now) == VisitStatus.completed &&
        now.difference(visit.end).inDays <= 30 &&
        !reviews.any((r) => r.appointmentId == visit.id)) {
      add(
        NoticeKind.review,
        'How was ${doctor.name}?',
        'Your review helps other patients choose',
        visit.end.add(const Duration(hours: 2)),
        visit.id,
      );
    }
  }
  for (final bill in bills) {
    final status = bill.statusAt(now);
    if (status == BillStatus.paid) continue;
    add(
      NoticeKind.bill,
      status == BillStatus.overdue ? 'Bill is overdue' : 'Bill to pay',
      '${bill.title}, ${Fmt.money(bill.due)} by ${Fmt.dayMonth(bill.dueBy)}',
      bill.issuedAt,
      bill.id,
    );
  }
  for (final record in records) {
    if (now.difference(record.at).inDays > 14) continue;
    add(
      NoticeKind.record,
      '${record.kind.label} added',
      record.title,
      record.at,
      record.id,
    );
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}
