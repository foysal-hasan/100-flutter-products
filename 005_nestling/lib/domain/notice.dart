import 'package:nestling/core/core.dart';

import 'assembly.dart';
import 'order.dart';
import 'samples.dart';

enum NoticeKind { order, samples, parts }

/// One inbox message. [targetId] is an order or an owned item by [kind];
/// samples have a single page.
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

/// Derives the inbox from deliveries, samples and parts, newest first.
List<Notice> buildInbox({
  required DateTime now,
  required List<Order> orders,
  required List<SampleBox> samples,
  required List<PartRequest> parts,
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
        id: key,
        kind: kind,
        title: title,
        body: body,
        at: at,
        targetId: target,
      ),
    );
  }

  for (final order in orders) {
    final id = order.id;
    if (order.isCancelled) {
      add(
        .order,
        'cancelled-$id',
        'Order $id cancelled',
        'You pay nothing.',
        order.cancelledAt!,
        id,
      );
      continue;
    }
    final stage = order.stageAt(now);
    add(
      .order,
      '${stage.name}-$id',
      stage.label,
      order.lines.map((l) => l.name).join(', '),
      order.reachedAt(stage),
      id,
    );
    if (!order.isDeliveredAt(now)) {
      add(
        .order,
        'last-change-$id-${order.deliveryDay.day}',
        'Last day to change your delivery',
        'We come ${Fmt.weekday(order.deliveryDay)}, ${order.window.label}. '
            'After today the van is planned.',
        order.arrivesAt.subtract(Order.changeNotice + const Duration(days: 1)),
        id,
      );
    }
  }
  for (final box in samples) {
    add(
      .samples,
      'samples-${box.id}',
      'Your samples have arrived',
      'Look at them in the morning and at night. Light changes colour.',
      box.arrivesAt,
      box.id,
    );
  }
  for (final part in parts) {
    add(
      .parts,
      'part-${part.id}',
      '${part.name} has arrived',
      'Pick up the assembly where you left it.',
      part.arrivesAt,
      part.itemId,
    );
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}
