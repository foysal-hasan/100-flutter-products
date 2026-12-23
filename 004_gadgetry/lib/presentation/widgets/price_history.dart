import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import 'price_alert_sheet.dart';
import 'store_widgets.dart';

/// Stepped price line for the last 90 days with an alert button.
class PriceHistory extends StatelessWidget {
  const PriceHistory(this.gadget, {super.key});

  final Gadget gadget;

  static const _days = 90;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final prices = [
      for (var back = _days; back >= 0; back--)
        gadget.priceOn(now.subtract(Duration(days: back))),
    ];
    final alert = context.watch<CollectionCubit<PriceAlert>>().byId(gadget.id);
    final isLowest = gadget.price == gadget.lowestPrice;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isLowest
                ? 'Lowest price so far'
                : 'Lowest was ${Fmt.money(gadget.lowestPrice, decimals: 0)}',
            style: context.text.titleMedium?.copyWith(
              color: isLowest ? goodColor(context) : null,
            ),
          ),
          const SizedBox(height: Gap.md),
          SizedBox(
            height: 112,
            child: CustomPaint(
              painter: _StepPainter(
                prices: prices,
                target: alert?.target,
                line: context.colors.primary,
                grid: context.colors.outlineVariant,
                accent: context.colors.tertiary,
                label: context.text.labelSmall!.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text('90 days ago', style: context.text.labelSmall),
              ),
              Text('Today', style: context.text.labelSmall),
            ],
          ),
          const SizedBox(height: Gap.md),
          OutlinedButton.icon(
            onPressed: () =>
                context.sheet<void>((_) => PriceAlertSheet(gadget: gadget)),
            icon: Icon(
              alert == null
                  ? Icons.notification_add_outlined
                  : Icons.notifications_active_rounded,
            ),
            label: Text(
              alert == null
                  ? 'Tell me when it drops'
                  : 'Alert at ${Fmt.money(alert.target, decimals: 0)}',
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPainter extends CustomPainter {
  const _StepPainter({
    required this.prices,
    required this.target,
    required this.line,
    required this.grid,
    required this.accent,
    required this.label,
  });

  final List<double> prices;
  final double? target;
  final Color line;
  final Color grid;
  final Color accent;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [...prices, ?target];
    final high = values.reduce((a, b) => a > b ? a : b);
    final low = values.reduce((a, b) => a < b ? a : b);
    final range = high == low ? 1 : high - low;
    const gutter = 44.0;
    double y(double price) => 8 + (high - price) / range * (size.height - 16);
    double x(int i) => gutter + i / (prices.length - 1) * (size.width - gutter);
    for (final price in {high, low}) {
      canvas.drawLine(
        Offset(gutter, y(price)),
        Offset(size.width, y(price)),
        Paint()..color = grid,
      );
      TextPainter(
          text: TextSpan(text: Fmt.money(price, decimals: 0), style: label),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(0, y(price) - 7));
    }
    if (target != null) {
      final paint = Paint()
        ..color = accent
        ..strokeWidth = 1.6;
      for (var dash = gutter; dash < size.width; dash += 9) {
        canvas.drawLine(
          Offset(dash, y(target!)),
          Offset(dash + 5, y(target!)),
          paint,
        );
      }
    }
    final path = Path()..moveTo(x(0), y(prices.first));
    for (var i = 1; i < prices.length; i++) {
      path
        ..lineTo(x(i), y(prices[i - 1]))
        ..lineTo(x(i), y(prices[i]));
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.4,
      )
      ..drawCircle(
        Offset(size.width - 3, y(prices.last)),
        4.5,
        Paint()..color = line,
      );
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.target != target || old.prices != prices || old.line != line;
}
