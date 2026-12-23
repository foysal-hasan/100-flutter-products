import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';

/// Auditorium plan: a lit screen above rows with a centre aisle.
class SeatGrid extends StatelessWidget {
  const SeatGrid({
    super.key,
    required this.map,
    required this.selected,
    required this.onTap,
  });

  final SeatMap map;
  final Set<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 58,
        width: double.infinity,
        child: CustomPaint(
          painter: _ScreenPainter(context.colors.primary),
          child: Align(
            alignment: const Alignment(0, 0.4),
            child: Text(
              'Screen',
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
      for (final row in map.rows)
        Row(
          children: [
            SizedBox(
              width: 18,
              child: Text(row, style: context.text.labelSmall),
            ),
            for (var c = 1; c <= map.columns; c++) ...[
              if (c == map.columns ~/ 2 + 1) const SizedBox(width: 12),
              Expanded(
                child: _Seat(
                  seat: '$row$c',
                  map: map,
                  isSelected: selected.contains('$row$c'),
                  onTap: () => onTap('$row$c'),
                ),
              ),
            ],
            const SizedBox(width: 18),
          ],
        ),
    ],
  );
}

class _ScreenPainter extends CustomPainter {
  const _ScreenPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final curve = Path()
      ..moveTo(size.width * .06, 16)
      ..quadraticBezierTo(size.width * .5, -6, size.width * .94, 16);
    final beam = Path.from(curve)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .42), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        curve,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_ScreenPainter old) => old.color != color;
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.seat,
    required this.map,
    required this.isSelected,
    required this.onTap,
  });

  final String seat;
  final SeatMap map;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isTaken = map.taken.contains(seat);
    final tone = map.isPremium(seat) ? colors.tertiary : colors.primary;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !isTaken,
      label:
          'Seat $seat'
          '${map.isPremium(seat) ? ', premium' : ''}'
          '${map.isAccessible(seat) ? ', wheelchair space' : ''}'
          '${isTaken ? ', taken' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey(isTaken ? 'taken_$seat' : 'seat_$seat'),
        behavior: HitTestBehavior.opaque,
        onTap: isTaken ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 30,
          margin: const EdgeInsets.all(2.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isTaken
                ? colors.outlineVariant
                : tone.withValues(alpha: isSelected ? 1 : 0.16),
            border: isTaken
                ? null
                : Border.all(color: tone.withValues(alpha: 0.8)),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(10),
              bottom: Radius.circular(4),
            ),
          ),
          child: isTaken
              ? null
              : map.isAccessible(seat)
              ? Icon(
                  Icons.accessible_rounded,
                  size: 15,
                  color: isSelected ? colors.onPrimary : colors.onSurface,
                )
              : Text(
                  seat.substring(1),
                  style: context.text.labelSmall?.copyWith(
                    color: isSelected ? colors.surface : colors.onSurface,
                  ),
                ),
        ),
      ),
    );
  }
}
