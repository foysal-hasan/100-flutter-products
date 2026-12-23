import 'package:velour/core/core.dart';

import 'appointment.dart';
import 'order.dart';

enum NoticeKind { order, appointment }

/// One inbox message. [targetId] is an order or an appointment by [kind].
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

/// Derives the inbox from orders, trials and appointments, newest first.
List<Notice> buildInbox({
  required DateTime now,
  required List<Order> orders,
  required List<Appointment> appointments,
  required List<Stylist> stylists,
}) {
  final notices = <Notice>[];
  void add(
    NoticeKind kind,
    String key,
    String title,
    String body,
    DateTime at,
    String target,
  ) {
    if (at.isAfter(now)) return;
    notices.add(
      Notice(
        id: '$key-$target',
        kind: kind,
        title: title,
        body: body,
        at: at,
        targetId: target,
      ),
    );
  }

  for (final order in orders) {
    if (order.isCancelled) {
      add(
        .order,
        'cancelled',
        'Order cancelled',
        '${order.id}. You pay nothing.',
        order.cancelledAt!,
        order.id,
      );
      continue;
    }
    final stage = order.stageAt(now);
    if (order.kind == OrderKind.purchase || stage != OrderStage.delivered) {
      add(
        .order,
        stage.name,
        stage.label,
        order.id,
        order.placedAt.add(stage.after),
        order.id,
      );
    }
    if (order.kind == OrderKind.trial && order.isDeliveredAt(now)) {
      add(
        .order,
        'try',
        'Your trial box has arrived',
        'Keep what you love by ${Fmt.weekday(order.decideBefore)}.',
        order.deliveredAt,
        order.id,
      );
      if (order.trialPhaseAt(now) == TrialPhase.deciding) {
        add(
          .order,
          'decide',
          'Two days left to decide',
          'Pieces you do not send back are charged.',
          order.decideBefore.subtract(const Duration(days: 2)),
          order.id,
        );
      } else if (order.returnedAt == null) {
        add(
          .order,
          'charged',
          'Trial period ended',
          '${Fmt.money(order.chargedAt(now))} charged for the pieces you kept.',
          order.decideBefore,
          order.id,
        );
      }
    }
    if (order.kind == OrderKind.purchase && order.returnedAt != null) {
      add(
        .order,
        'returned',
        'Return received',
        '${Fmt.money(order.valueOf(order.returnedLineIds))} goes back to you.',
        order.returnedAt!,
        order.id,
      );
    }
  }
  final names = {for (final stylist in stylists) stylist.id: stylist.name};
  for (final appointment in appointments) {
    if (!appointment.isUpcoming(now)) continue;
    add(
      .appointment,
      'soon',
      '${appointment.service.label} ${Fmt.weekday(appointment.startsAt)}',
      'With ${names[appointment.stylistId] ?? 'your stylist'} at '
          '${Fmt.time(appointment.startsAt)}. Changes are free until a day '
          'before.',
      appointment.startsAt.subtract(const Duration(days: 3)),
      appointment.id,
    );
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}
