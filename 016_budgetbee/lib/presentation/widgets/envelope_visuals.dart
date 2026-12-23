import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/envelope.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';

const honey = Color(0xFFF5B700);
const ink = Color(0xFF2B2411);

const envelopeIcons = <String, IconData>{
  'cart': Icons.shopping_basket_rounded,
  'food': Icons.ramen_dining_rounded,
  'car': Icons.directions_bus_rounded,
  'home': Icons.cottage_rounded,
  'bolt': Icons.bolt_rounded,
  'fun': Icons.celebration_rounded,
  'health': Icons.favorite_rounded,
  'shirt': Icons.checkroom_rounded,
  'play': Icons.play_circle_rounded,
  'umbrella': Icons.umbrella_rounded,
  'travel': Icons.flight_rounded,
  'gift': Icons.card_giftcard_rounded,
  'pet': Icons.pets_rounded,
  'school': Icons.school_rounded,
};

const envelopeColors = [
  0xFF2F9E44,
  0xFFE8590C,
  0xFF1C7ED6,
  0xFF7048E8,
  0xFFD6336C,
  0xFF0CA678,
  0xFFE67700,
  0xFF1098AD,
];

IconData iconFor(Envelope? e) => envelopeIcons[e?.icon] ?? Icons.mail_rounded;

/// Envelope colour, lifted in dark mode so it stays legible as text.
Color toneOf(BuildContext context, Envelope? envelope) {
  if (envelope == null) return context.colors.onSurfaceVariant;
  final color = Color(envelope.color);
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness(hsl.lightness.clamp(0.62, 1.0)).toColor();
}

/// Envelope card with a drawn flap and a fill level.
class EnvelopeCard extends StatelessWidget {
  const EnvelopeCard({super.key, required this.status, required this.onTap});

  final EnvelopeStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final envelope = status.envelope;
    final color = Color(envelope.color);
    final health = status.health(
      lowAt: context.watch<PrefsCubit>().state.lowAt,
    );
    final over = health == EnvelopeHealth.overspent;
    final goal = envelope.goal;
    final (value, caption) = goal != null
        ? (
            goal <= 0 ? 0.0 : status.available / goal,
            'of ${context.money(goal, exact: false)} goal',
          )
        : (
            status.usedRatio,
            over
                ? 'overspent'
                : 'left of ${context.money(status.funded, exact: false)}',
          );
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 54,
              child: CustomPaint(
                painter: FlapPainter(color),
                child: Align(
                  alignment: const Alignment(0, -0.35),
                  child: Icon(iconFor(envelope), color: Colors.white, size: 24),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      envelope.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    const Spacer(),
                    FittedBox(
                      child: Text(
                        context.money(status.available.abs(), exact: false),
                        style: context.text.titleLarge?.copyWith(
                          color: over ? context.colors.error : null,
                        ),
                      ),
                    ),
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: over
                            ? context.colors.error
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      value: value.clamp(0.0, 1.0),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                      color: over ? context.colors.error : color,
                      backgroundColor: color.withValues(alpha: 0.16),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlapPainter extends CustomPainter {
  const FlapPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    final flap = Path()
      ..lineTo(size.width / 2 - 10, size.height - 5)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 1,
        size.width / 2 + 10,
        size.height - 5,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(flap, Paint()..color = color);
  }

  @override
  bool shouldRepaint(FlapPainter old) => old.color != color;
}

/// Honey panel with a comb pattern in the corner.
class HoneyPanel extends StatelessWidget {
  const HoneyPanel({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: honey,
    borderRadius: BorderRadius.circular(28),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: CustomPaint(
        painter: const CombPainter(),
        child: Padding(padding: const EdgeInsets.all(22), child: child),
      ),
    ),
  );
}

class CombPainter extends CustomPainter {
  const CombPainter({this.opacity = 0.2});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 34.0;
    const height = radius * 1.732;
    canvas.clipRect(Offset.zero & size);
    for (final (i, (column, row)) in const [
      (0, 0),
      (0, 1),
      (1, 0),
      (1, 1),
      (2, 0),
      (0, 2),
    ].indexed) {
      final center = Offset(
        size.width - 18 - column * radius * 1.6,
        8 + row * height * 1.06 + (column.isOdd ? height * 0.53 : 0),
      );
      final path = Path();
      for (var k = 0; k < 6; k++) {
        final point = center + Offset.fromDirection(k * 1.0472, radius);
        k == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path..close(),
        Paint()
          ..color = Colors.white.withValues(alpha: opacity * (1 - i * 0.12)),
      );
    }
  }

  @override
  bool shouldRepaint(CombPainter old) => old.opacity != opacity;
}
