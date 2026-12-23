import 'package:posly/core/core.dart';

import 'item.dart';
import 'sale.dart';
import 'shift.dart';
import 'ticket.dart';

enum NoticeKind { soldOut, lowStock, longShift, oldTicket, variance }

/// Alert derived from live data.
class Notice extends Equatable {
  const Notice(this.id, this.kind, this.title, this.detail, this.targetId);

  final String id;
  final NoticeKind kind;
  final String title;
  final String detail;
  final String targetId;

  @override
  List<Object?> get props => [id];
}

/// Drawer differences above this are reported.
const varianceAlertCents = 200;

List<Notice> notices({
  required Iterable<Item> items,
  required Iterable<Shift> shifts,
  required Iterable<Sale> sales,
  required Iterable<OpenTicket> openTickets,
  required String Function(int cents) money,
  required DateTime now,
}) => [
  for (final s in shifts)
    if (s.isOpen && now.difference(s.openedAt).inHours >= 14)
      Notice(
        'shift-${s.id}',
        NoticeKind.longShift,
        'The drawer is still open',
        'Opened ${Fmt.weekday(s.openedAt)} by ${s.openedBy}. Count and close it.',
        s.id,
      ),
  for (final t in openTickets)
    if (now.difference(t.openedAt).inHours >= 3)
      Notice(
        'ticket-${t.id}',
        NoticeKind.oldTicket,
        '${t.ticket.name} has been open for ${now.difference(t.openedAt).inHours} hours',
        '${money(t.ticket.totalCents)} not paid yet',
        t.id,
      ),
  for (final i in items)
    if (i.isActive && i.isSoldOut)
      Notice(
        'out-${i.id}',
        NoticeKind.soldOut,
        '${i.name} is sold out',
        'Hidden from new tickets until you restock',
        i.id,
      )
    else if (i.isActive && i.isLow)
      Notice(
        'low-${i.id}-${i.stock}',
        NoticeKind.lowStock,
        '${i.name} is running low',
        '${i.stock} left',
        i.id,
      ),
  for (final s in shifts)
    if (!s.isOpen && now.difference(s.closedAt!).inDays <= 7)
      if (DrawerSummary(s, sales).varianceCents case final difference?
          when difference.abs() > varianceAlertCents)
        Notice(
          'variance-${s.id}',
          NoticeKind.variance,
          difference < 0
              ? '${money(-difference)} missing in the drawer'
              : '${money(difference)} too much in the drawer',
          'Shift of ${Fmt.weekday(s.openedAt)}, closed by ${s.closedBy}',
          s.id,
        ),
];
