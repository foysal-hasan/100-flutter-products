import 'package:pipeline_crm/core/core.dart';

import 'activity.dart';
import 'deal.dart';
import 'quote.dart';
import 'team.dart';

enum NoticeKind { overdue, closeDate, approval, expiring, idle }

/// Inbox item derived from live data. The id is stable, so read state survives.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.at,
    required this.dealId,
    this.quoteId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String detail;
  final DateTime at;
  final String dealId;
  final String? quoteId;

  @override
  List<Object?> get props => [id];
}

/// Everything that needs the user's attention. Reps hear about their own deals,
/// managers about the whole team and pending approvals.
List<Notice> notices({
  required Iterable<Deal> deals,
  required Iterable<Activity> activities,
  required Iterable<Quote> quotes,
  required Access access,
  required DateTime now,
}) {
  final visible = {
    for (final d in deals)
      if (access.isManager || d.ownerId == access.memberId) d.id: d,
  };
  return [
    for (final a in activities)
      if (a.isOverdue(now) && visible.containsKey(a.dealId))
        Notice(
          id: 'overdue-${a.id}',
          kind: NoticeKind.overdue,
          title: '${a.type.label} overdue: ${a.subject}',
          detail: visible[a.dealId]!.title,
          at: a.due,
          dealId: a.dealId,
        ),
    for (final d in visible.values) ...[
      if (d.isPastClose(now))
        Notice(
          id: 'close-${d.id}-${d.closeDate.toIso8601String()}',
          kind: NoticeKind.closeDate,
          title: 'Close date passed',
          detail: '${d.title}: set a new date or close the deal',
          at: d.closeDate,
          dealId: d.id,
        ),
      if (d.isIdle(now))
        Notice(
          id: 'idle-${d.id}-${d.lastTouch.toIso8601String()}',
          kind: NoticeKind.idle,
          title: 'Quiet for ${d.idleDays(now)} days',
          detail: d.title,
          at: d.lastTouch.add(Duration(days: d.stage.idleLimit! + 1)),
          dealId: d.id,
        ),
    ],
    for (final q in quotes)
      if (visible[q.dealId] case final deal?) ...[
        if (q.status == QuoteStatus.pending && access.isManager)
          Notice(
            id: 'approval-${q.id}-${q.discount}',
            kind: NoticeKind.approval,
            title: '${q.number} needs approval',
            detail: '${deal.title}: ${q.discount.toStringAsFixed(0)}% discount',
            at: q.createdAt,
            dealId: q.dealId,
            quoteId: q.id,
          ),
        if (q.status == QuoteStatus.sent &&
            q.validUntil.dateOnly.difference(now.dateOnly).inDays <= 5)
          Notice(
            id: 'expiry-${q.id}-${q.validUntil.toIso8601String()}',
            kind: NoticeKind.expiring,
            title: q.isExpired(now)
                ? '${q.number} expired'
                : '${q.number} expires soon',
            detail: '${deal.title}: valid until ${Fmt.dayMonth(q.validUntil)}',
            at: now.dateOnly,
            dealId: q.dealId,
            quoteId: q.id,
          ),
      ],
  ]..sort((a, b) => b.at.compareTo(a.at));
}
