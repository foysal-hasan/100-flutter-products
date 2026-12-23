import 'dart:math' as math;

import 'package:brewhouse/core/core.dart';

import '../../domain/pickup_order.dart';
import '../formatting.dart';

/// Order status with the code to show at the counter.
class PickupTicket extends StatelessWidget {
  const PickupTicket({
    super.key,
    required this.order,
    required this.stage,
    required this.now,
  });

  final PickupOrder order;
  final OrderStage stage;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final wait = order.pickupAt.difference(now).inMinutes + 1;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stage.label, style: context.text.headlineSmall),
                    Text(switch (stage) {
                      OrderStage.received => 'You can still cancel for free',
                      OrderStage.brewing =>
                        'Ready around ${Fmt.time(order.pickupAt)}',
                      OrderStage.ready => 'Show this code at the counter',
                      OrderStage.collected =>
                        '${dayLabel(order.collectedAt ?? order.pickupAt)} at '
                            '${Fmt.time(order.collectedAt ?? order.pickupAt)}',
                      OrderStage.cancelled =>
                        '${dayLabel(order.cancelledAt!)} at '
                            '${Fmt.time(order.cancelledAt!)}',
                    }, style: muted),
                  ],
                ),
              ),
              if (stage.isActive && stage != OrderStage.ready)
                ProgressRing(
                  size: 68,
                  thickness: 7,
                  value: order.progressAt(now),
                  child: Text(
                    wait > 60 ? Fmt.time(order.pickupAt) : '$wait\nmin',
                    textAlign: TextAlign.center,
                    style: context.text.labelLarge?.copyWith(height: 1.1),
                  ),
                ),
            ],
          ),
          if (stage.isActive) ...[
            const SizedBox(height: Gap.lg),
            Container(
              width: 164,
              height: 164,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.colors.outlineVariant),
              ),
              child: CustomPaint(painter: _CodePainter(order.code)),
            ),
            const SizedBox(height: Gap.md),
            Text(
              order.code,
              style: context.text.headlineMedium?.copyWith(letterSpacing: 2),
            ),
          ],
        ],
      ),
    );
  }
}

/// Decorative matrix derived from the order code. Baristas read the text.
class _CodePainter extends CustomPainter {
  const _CodePainter(this.code);

  final String code;

  static const _cells = 21;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _cells;
    final ink = Paint()..color = const Color(0xFF2A1B14);
    final random = math.Random(
      code.codeUnits.fold<int>(7, (sum, c) => sum * 31 + c),
    );
    bool corner(int x, int y) =>
        (x < 8 && y < 8) ||
        (x > _cells - 9 && y < 8) ||
        (x < 8 && y > _cells - 9);
    for (var y = 0; y < _cells; y++) {
      for (var x = 0; x < _cells; x++) {
        final on = random.nextDouble() < 0.48;
        if (!on || corner(x, y)) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x * cell, y * cell, cell * 0.94, cell * 0.94),
            Radius.circular(cell * 0.3),
          ),
          ink,
        );
      }
    }
    final frame = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell;
    for (final (x, y) in const [(0, 0), (_cells - 7, 0), (0, _cells - 7)]) {
      final box = Rect.fromLTWH(x * cell, y * cell, cell * 7, cell * 7);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            box.deflate(cell / 2),
            Radius.circular(cell * 1.6),
          ),
          frame,
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            box.deflate(cell * 2),
            Radius.circular(cell * 0.8),
          ),
          ink,
        );
    }
  }

  @override
  bool shouldRepaint(_CodePainter old) => old.code != code;
}
