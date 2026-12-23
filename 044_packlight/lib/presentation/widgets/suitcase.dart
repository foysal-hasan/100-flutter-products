import 'dart:math' as math;

import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';

/// X-ray of a bag: folded layers stack up by category in proportion to their
/// weight. A dashed line marks the allowance.
class SuitcaseXray extends StatelessWidget {
  const SuitcaseXray({
    super.key,
    required this.trip,
    required this.bag,
    this.height = 190,
  });

  final Trip trip;
  final Luggage bag;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isOver = trip.spareOf(bag) < 0;
    return Semantics(
      label:
          '${bag.name}, ${Fmt.percent(trip.loadOf(bag))} of the allowance used',
      child: SizedBox(
        height: height,
        width: height * 0.82,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => CustomPaint(
            painter: _SuitcasePainter(
              layers: [
                (context.colors.onSurfaceVariant, bag.tareGrams),
                for (final c in ItemCategory.values)
                  (c.color, trip.gramsIn(c, luggageId: bag.id)),
              ],
              limit: bag.limitGrams,
              growth: t,
              shell: isOver ? context.colors.error : context.colors.primary,
              inside: context.colors.surfaceContainerLow,
              line: context.colors.onSurface,
              isSoft: bag.kind == LuggageKind.personal,
            ),
          ),
        ),
      ),
    );
  }
}

class _SuitcasePainter extends CustomPainter {
  const _SuitcasePainter({
    required this.layers,
    required this.limit,
    required this.growth,
    required this.shell,
    required this.inside,
    required this.line,
    required this.isSoft,
  });

  final List<(Color, int)> layers;
  final int limit;
  final double growth;
  final Color shell;
  final Color inside;
  final Color line;
  final bool isSoft;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.045;
    final frame = Paint()
      ..color = shell
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final body = RRect.fromLTRBR(
      stroke / 2,
      h * 0.17,
      w - stroke / 2,
      h * (isSoft ? 0.98 : 0.94),
      Radius.circular(w * (isSoft ? 0.16 : 0.10)),
    );
    // Handle.
    if (isSoft) {
      canvas.drawArc(
        Rect.fromLTRB(w * 0.28, h * 0.02, w * 0.72, h * 0.34),
        math.pi,
        math.pi,
        false,
        frame,
      );
    } else {
      canvas.drawRRect(
        RRect.fromLTRBR(
          w * 0.34,
          h * 0.03,
          w * 0.66,
          h * 0.24,
          Radius.circular(w * 0.05),
        ),
        frame,
      );
      for (final x in const [0.22, 0.78]) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            w * (x - 0.05),
            h * 0.93,
            w * (x + 0.05),
            h,
            Radius.circular(w * 0.03),
          ),
          Paint()..color = shell,
        );
      }
    }
    canvas
      ..drawRRect(body, Paint()..color = inside)
      ..save()
      ..clipRRect(body.deflate(stroke / 2));
    final top = body.top + stroke;
    final bottom = body.bottom - stroke / 2;
    final total = layers.fold(0, (sum, l) => sum + l.$2);
    // The allowance sits at 86% of the height; heavier loads rise above it.
    final scale = (bottom - top) * 0.86 / math.max(limit, total * 0.86);
    var y = bottom;
    for (final (i, (color, grams)) in layers.indexed) {
      final thickness = grams * scale * growth;
      if (thickness < 0.5) continue;
      final folds = math.max(1, (thickness / (h * 0.055)).round());
      for (var f = 0; f < folds; f++) {
        final fold = thickness / folds;
        final inset = ((i * 7 + f * 5) % 4) * w * 0.012 + stroke * 0.8;
        canvas.drawRRect(
          RRect.fromLTRBR(
            body.left + inset,
            y - fold + 1,
            body.right - inset,
            y - 0.5,
            Radius.circular(math.min(fold * 0.45, w * 0.04)),
          ),
          Paint()
            ..color = Color.lerp(color, Colors.white, f.isEven ? 0.08 : 0.24)!,
        );
        y -= fold;
      }
    }
    canvas.restore();
    final limitY = bottom - limit * scale;
    final dash = Paint()
      ..color = line.withValues(alpha: 0.7)
      ..strokeWidth = 1.6;
    for (var x = body.left + stroke; x < body.right - stroke; x += 9) {
      canvas.drawLine(Offset(x, limitY), Offset(x + 5, limitY), dash);
    }
    canvas.drawRRect(body, frame);
  }

  @override
  bool shouldRepaint(_SuitcasePainter old) => true;
}

/// Load of a bag against its limit.
class LoadBar extends StatelessWidget {
  const LoadBar({super.key, required this.trip, required this.bag});

  final Trip trip;
  final Luggage bag;

  @override
  Widget build(BuildContext context) {
    final spare = trip.spareOf(bag);
    final tone = spare < 0 ? context.colors.error : context.colors.primary;
    final unit = context.unit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        LinearProgressIndicator(
          value: trip.loadOf(bag).clamp(0.0, 1.0),
          minHeight: 9,
          color: tone,
          backgroundColor: tone.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(3),
        ),
        Text(
          spare < 0
              ? '${unit.large(-spare)} over ${unit.large(bag.limitGrams)}'
              : '${unit.large(spare)} spare of ${unit.large(bag.limitGrams)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelLarge?.copyWith(color: tone),
        ),
      ],
    );
  }
}
