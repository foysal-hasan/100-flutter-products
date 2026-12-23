import 'package:parcelo/core/core.dart';

import 'claim.dart';
import 'shipment.dart';

enum NoticeKind { scan, action, late, claim }

/// An inbox entry computed from tracking events, deadlines and claims.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    required this.shipmentId,
    this.claimId,
  });

  final String id;
  final NoticeKind kind;
  final DateTime at;
  final String title;
  final String body;
  final String shipmentId;
  final String? claimId;

  /// Older entries stop asking for attention even when never opened.
  bool isFreshAt(DateTime now) =>
      now.difference(at) < const Duration(hours: 36);

  @override
  List<Object?> get props => [id, kind, at, title, body, shipmentId, claimId];
}

/// Newest first, covering the last [days]. With [onlyImportant], routine scans
/// are left out.
List<Notice> buildNotices({
  required Iterable<Shipment> shipments,
  required Iterable<Claim> claims,
  required DateTime now,
  bool onlyImportant = false,
  int days = 7,
}) {
  final since = now.subtract(Duration(days: days));
  final notices = <Notice>[];
  for (final s in shipments) {
    for (final event in s.events) {
      final isRoutine =
          event.status == ShipmentStatus.pickedUp ||
          event.status == ShipmentStatus.inTransit;
      if (event.time.isBefore(since) ||
          event.status == ShipmentStatus.registered ||
          onlyImportant && isRoutine) {
        continue;
      }
      final needsAction = event == s.events.last && s.status.needsAction;
      final deadline = event == s.events.last ? s.collectBy : null;
      notices.add(
        Notice(
          id: 'scan-${s.id}-${event.time.toIso8601String()}',
          kind: needsAction ? NoticeKind.action : NoticeKind.scan,
          at: event.time,
          title: s.title,
          body: deadline != null
              ? 'Collect it at ${event.detail} by ${Fmt.weekday(deadline)}.'
              : needsAction
              ? 'Nobody was home. Choose what happens next.'
              : '${event.status.label}, ${event.place}',
          shipmentId: s.id,
        ),
      );
    }
    if (!s.isFinished && s.isLate(now)) {
      final due = s.eta.dateOnly;
      notices.add(
        Notice(
          id: 'late-${s.id}-${due.toIso8601String()}',
          kind: NoticeKind.late,
          at: DateTime(due.year, due.month, due.day + 1),
          title: '${s.title} is late',
          body: 'It was due ${Fmt.weekday(due)}.',
          shipmentId: s.id,
        ),
      );
    }
  }
  for (final claim in claims) {
    if (claim.createdAt.isBefore(since) || claim.status.isOpen) continue;
    notices.add(
      Notice(
        id: 'claim-${claim.id}-${claim.status.name}',
        kind: NoticeKind.claim,
        at: claim.createdAt.add(const Duration(days: 2)),
        title: 'Claim ${claim.status.label.toLowerCase()}',
        body: claim.answer,
        shipmentId: claim.shipmentId,
        claimId: claim.id,
      ),
    );
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}
