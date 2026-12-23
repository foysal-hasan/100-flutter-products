import 'dart:math' as math;

import 'package:hydrate/core/core.dart';

import '../../domain/hydration_book.dart';

/// Month grid where each day is a drop filled to its progress.
class DropCalendar extends StatelessWidget {
  const DropCalendar({
    super.key,
    required this.month,
    required this.book,
    required this.onMonth,
    required this.onDay,
  });

  final DateTime month;
  final HydrationBook book;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = DateTime(month.year, month.month + 1, 0).day;
    final offset = month.weekday - 1;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', month),
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: month.isBefore(DateTime(now.year, now.month))
                    ? () => onMonth(DateTime(month.year, month.month + 1))
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final letter in 'MTWTFSS'.split(''))
                Expanded(
                  child: Text(
                    letter,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var row = 0; row * 7 < offset + days; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _cell(context, row * 7 + column - offset + 1, days),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, int number, int days) {
    if (number < 1 || number > days) return const SizedBox(height: 46);
    final day = DateTime(month.year, month.month, number);
    final future = day.isAfter(DateTime.now());
    final progress = future ? 0.0 : book.progressOn(day);
    return InkResponse(
      radius: 24,
      onTap: future ? null : () => onDay(day),
      child: Semantics(
        label: '$number, ${Fmt.percent(progress)} of goal',
        excludeSemantics: true,
        child: SizedBox(
          height: 46,
          child: CustomPaint(
            painter: _DropPainter(
              level: progress.clamp(0, 1),
              color: context.colors.primary,
              today: day.isSameDay(DateTime.now()),
              accent: context.colors.tertiary,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: Text(
                  '$number',
                  style: context.text.labelSmall?.copyWith(
                    color: progress >= 0.6
                        ? context.colors.onPrimary
                        : future
                        ? context.colors.outline
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DropPainter extends CustomPainter {
  const _DropPainter({
    required this.level,
    required this.color,
    required this.today,
    required this.accent,
  });

  final double level;
  final Color color;
  final bool today;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 14.0;
    final center = Offset(size.width / 2, size.height - radius - 5);
    final tip = Offset(center.dx, 3);
    const spread = math.pi / 5;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        center.dx + 6,
        center.dy - radius,
        center.dx + radius * math.cos(spread),
        center.dy - radius * math.sin(spread),
      )
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius),
        -spread,
        math.pi + spread * 2,
        false,
      )
      ..quadraticBezierTo(center.dx - 6, center.dy - radius, tip.dx, tip.dy)
      ..close();
    final bounds = path.getBounds();
    canvas
      ..drawPath(path, Paint()..color = color.withValues(alpha: 0.13))
      ..save()
      ..clipPath(path)
      ..drawRect(
        Rect.fromLTRB(
          bounds.left,
          bounds.bottom - bounds.height * level,
          bounds.right,
          bounds.bottom,
        ),
        Paint()..color = color.withValues(alpha: level >= 1 ? 1 : 0.6),
      )
      ..restore();
    if (today) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = accent,
      );
    }
  }

  @override
  bool shouldRepaint(_DropPainter old) =>
      old.level != level || old.color != color || old.today != today;
}
