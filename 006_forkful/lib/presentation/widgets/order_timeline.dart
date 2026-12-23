import 'package:forkful/core/core.dart';

import '../../domain/food_order.dart';

/// Horizontal progress through the stages of an active order.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.order, required this.stage});

  final FoodOrder order;
  final OrderStage stage;

  static const _steps = [
    (OrderStage.confirmed, Icons.receipt_long_rounded, 'Confirmed'),
    (OrderStage.preparing, Icons.soup_kitchen_rounded, 'Cooking'),
    (OrderStage.onTheWay, Icons.delivery_dining_rounded, 'On the way'),
    (OrderStage.delivered, Icons.home_rounded, 'Delivered'),
  ];

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, (step, icon, label)) in _steps.indexed)
        Expanded(
          child: Column(
            spacing: 6,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Bar(
                      visible: i > 0,
                      done: step.index <= stage.index,
                    ),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: step.index <= stage.index
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                    ),
                    child: Icon(
                      order.pickup && step == OrderStage.onTheWay
                          ? Icons.shopping_bag_rounded
                          : icon,
                      size: 20,
                      color: step.index <= stage.index
                          ? context.colors.onPrimary
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                  Expanded(
                    child: _Bar(
                      visible: i < _steps.length - 1,
                      done: step.index < stage.index,
                    ),
                  ),
                ],
              ),
              Text(
                order.pickup && step == OrderStage.onTheWay
                    ? 'Ready'
                    : order.pickup && step == OrderStage.delivered
                    ? 'Collected'
                    : label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: context.text.labelSmall?.copyWith(
                  fontWeight: step == stage ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.visible, required this.done});

  final bool visible;
  final bool done;

  @override
  Widget build(BuildContext context) => Container(
    height: 4,
    color: !visible
        ? Colors.transparent
        : done
        ? context.colors.primary
        : context.colors.outlineVariant,
  );
}
