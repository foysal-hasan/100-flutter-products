import 'package:equatable/equatable.dart';

import 'costs.dart';
import 'service.dart';
import 'vehicle.dart';

enum NoticeKind { service, document, budget }

/// An inbox entry computed from reminders, papers and spending.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.isUrgent,
    required this.title,
    required this.vehicle,
    this.status,
    this.document,
    this.spentCents = 0,
  });

  final String id;
  final NoticeKind kind;
  final bool isUrgent;
  final String title;
  final Vehicle vehicle;
  final ServiceStatus? status;
  final VehicleDocument? document;
  final int spentCents;

  @override
  List<Object?> get props => [id, kind, isUrgent, title, vehicle];
}

/// Notices for one vehicle, urgent first. Documents warn [warnDays] ahead.
List<Notice> buildNotices({
  required Vehicle vehicle,
  required Iterable<ServiceStatus> services,
  required Iterable<VehicleDocument> documents,
  required int spentThisMonthCents,
  required int? budgetCents,
  required int warnDays,
  required DateTime now,
}) {
  final level = budgetLevel(spentThisMonthCents, budgetCents);
  final month = '${now.year}-${now.month}';
  return [
    for (final s in services)
      if (s.urgency != ServiceUrgency.fine)
        Notice(
          id: 'service-${s.task.id}-${s.task.lastOdometer}-${s.urgency.name}',
          kind: NoticeKind.service,
          isUrgent: s.urgency == ServiceUrgency.overdue,
          title: s.urgency == ServiceUrgency.overdue
              ? '${s.task.title} is due'
              : '${s.task.title} is coming up',
          vehicle: vehicle,
          status: s,
        ),
    for (final d in documents)
      if (d.vehicleId == vehicle.id && d.daysLeft(now) <= warnDays)
        Notice(
          id:
              'document-${d.id}-${d.expiresOn.toIso8601String()}-'
              '${d.daysLeft(now) < 0}',
          kind: NoticeKind.document,
          isUrgent: d.daysLeft(now) < 0,
          title: d.daysLeft(now) < 0
              ? '${d.kind.label} has expired'
              : '${d.kind.label} expires soon',
          vehicle: vehicle,
          document: d,
        ),
    if (level == BudgetLevel.close || level == BudgetLevel.over)
      Notice(
        id: 'budget-${vehicle.id}-$month-${level.name}',
        kind: NoticeKind.budget,
        isUrgent: level == BudgetLevel.over,
        title: level == BudgetLevel.over
            ? 'Monthly budget passed'
            : 'Close to your monthly budget',
        vehicle: vehicle,
        spentCents: spentThisMonthCents,
      ),
  ]..sort((a, b) {
    if (a.isUrgent == b.isUrgent) return a.kind.index.compareTo(b.kind.index);
    return a.isUrgent ? -1 : 1;
  });
}
