import 'package:plantora/core/core.dart';

import 'care_schedule.dart';
import 'garden.dart';
import 'order.dart';

enum NoticeKind {
  care('Care'),
  order('Orders');

  const NoticeKind(this.label);

  final String label;
}

/// One inbox message. [targetId] is a garden plant or an order by [kind].
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.targetId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, at, targetId];
}

/// Derives the inbox from overdue care and orders, newest first.
List<Notice> buildInbox({
  required DateTime now,
  required CareSchedule schedule,
  required List<GardenPlant> plants,
  required List<Order> orders,
}) {
  final notices = <Notice>[
    for (final task in schedule.tasks(plants))
      if (task.daysLeft(now) < 0)
        Notice(
          id: 'late-${task.plant.id}-${task.kind.name}-${task.dueOn.toIso8601String()}',
          kind: NoticeKind.care,
          title: '${task.kind.label} ${task.plant.nickname}',
          body:
              '${-task.daysLeft(now)} ${task.daysLeft(now) == -1 ? 'day' : 'days'} '
              'late. ${task.species.tip}',
          at: DateTime(
            task.dueOn.year,
            task.dueOn.month,
            task.dueOn.day + 1,
            8,
          ),
          targetId: task.plant.id,
        ),
  ];
  for (final order in orders) {
    void add(String id, String title, String body, DateTime at) => notices.add(
      Notice(
        id: '$id-${order.id}',
        kind: NoticeKind.order,
        title: title,
        body: body,
        at: at,
        targetId: order.id,
      ),
    );
    if (order.isCancelled) {
      add(
        'cancelled',
        'Order ${order.id} cancelled',
        '${Fmt.money(order.total)} goes back to you.',
        order.cancelledAt!,
      );
      continue;
    }
    final stage = order.stageAt(now);
    add(
      stage.name,
      stage.label,
      '${order.id}. ${stage.detail}.',
      order.reachedAt(stage),
    );
    for (final claim in order.claims) {
      add(
        'claim-${claim.lineId}',
        'Claim accepted',
        claim.resolution == ClaimResolution.refund
            ? 'Your refund is on its way.'
            : 'A healthy replacement ships with the next van.',
        claim.at,
      );
    }
    final reminder = order.guaranteedUntil.subtract(const Duration(days: 3));
    if (order.lines.any((l) => order.canClaim(l, now)) &&
        !now.isBefore(reminder)) {
      add(
        'guarantee',
        'Guarantee ends ${Fmt.weekday(order.guaranteedUntil)}',
        'Is everything from ${order.id} still healthy?',
        reminder,
      );
    }
  }
  return notices.where((n) => !n.at.isAfter(now)).toList()
    ..sort((a, b) => b.at.compareTo(a.at));
}
