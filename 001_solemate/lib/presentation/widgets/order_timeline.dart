import 'package:solemate/core/core.dart';

import '../../domain/order.dart';

class OrderTimeline extends StatelessWidget {
  const OrderTimeline(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final current = order.stageAt(DateTime.now());
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 2),
      child: Column(
        children: [
          for (final stage in OrderStage.values)
            _Step(
              stage: stage,
              time: order.reachedAt(stage),
              isReached: stage.index <= current.index,
              isCurrent: stage == current,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.stage,
    required this.time,
    required this.isReached,
    required this.isCurrent,
  });

  final OrderStage stage;
  final DateTime time;
  final bool isReached;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final tone = isReached
        ? context.colors.primary
        : context.colors.outlineVariant;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Column(
            children: [
              Icon(
                isReached
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: tone,
              ),
              if (stage != OrderStage.delivered)
                Expanded(child: Container(width: 2, color: tone)),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage.label,
                    style: context.text.titleSmall?.copyWith(
                      color: isReached ? null : context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    isReached
                        ? '${Fmt.weekday(time)} at ${Fmt.time(time)}'
                        : 'Expected ${Fmt.weekday(time)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (isCurrent)
                    Text(stage.detail, style: context.text.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
