import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';

/// Painted bay plan: rows of six bays separated by driving lanes.
class LotMap extends StatelessWidget {
  const LotMap({
    super.key,
    required this.lot,
    this.level = 0,
    this.selected,
    this.mine,
    this.onSelected,
  });

  final ParkingLot lot;

  /// Zero-based level to draw.
  final int level;
  final int? selected;

  /// Bay of the driver's active session in this lot.
  final int? mine;

  /// Null makes the plan read-only.
  final ValueChanged<int>? onSelected;

  static const height = 408.0;
  static const _gutter = 12.0;
  static const _bayHeight = 72.0;

  /// Rectangle of [bay] on its own level.
  static Rect bayRect(int bay, double width) {
    final spot = bay % ParkingLot.baysPerLevel;
    final bayWidth = (width - _gutter * 2) / 6;
    const tops = [12.0, 126.0, 202.0, 324.0];
    return Rect.fromLTWH(
      _gutter + spot % 6 * bayWidth,
      tops[spot ~/ 6],
      bayWidth,
      _bayHeight,
    ).deflate(2);
  }

  Iterable<int> get _bays => Iterable.generate(
    ParkingLot.baysPerLevel,
    (spot) => level * ParkingLot.baysPerLevel + spot,
  );

  void _tap(Offset position, double width) {
    for (final bay in _bays) {
      if (bayRect(bay, width).contains(position) &&
          !lot.occupied.contains(bay) &&
          bay != mine) {
        onSelected!(bay);
      }
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GestureDetector(
      onTapUp: onSelected == null
          ? null
          : (details) => _tap(details.localPosition, constraints.maxWidth),
      child: Semantics(
        label: '${lot.name}, plan of level ${level + 1}',
        child: CustomPaint(
          size: Size(constraints.maxWidth, height),
          painter: _LotPainter(
            lot: lot,
            bays: _bays.toList(),
            selected: selected,
            mine: mine,
            primary: context.colors.primary,
            accent: context.colors.tertiary,
            isDark: Theme.of(context).brightness == Brightness.dark,
            label: context.text.labelLarge!,
          ),
        ),
      ),
    ),
  );
}

class _LotPainter extends CustomPainter {
  const _LotPainter({
    required this.lot,
    required this.bays,
    required this.selected,
    required this.mine,
    required this.primary,
    required this.accent,
    required this.isDark,
    required this.label,
  });

  final ParkingLot lot;
  final List<int> bays;
  final int? selected;
  final int? mine;
  final Color primary;
  final Color accent;
  final bool isDark;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)),
      Paint()
        ..color = isDark ? const Color(0xFF1C2230) : const Color(0xFF3B4456),
    );
    final lane = Paint()
      ..color = accent.withValues(alpha: 0.8)
      ..strokeWidth = 2;
    for (final y in [105.0, 299.0]) {
      for (var x = 20.0; x < size.width - 20; x += 26) {
        canvas.drawLine(Offset(x, y), Offset(x + 13, y), lane);
      }
    }
    for (final bay in bays) {
      final rect = LotMap.bayRect(bay, size.width);
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      final taken = lot.occupied.contains(bay) || bay == mine;
      canvas.drawRRect(
        shape,
        Paint()
          ..color = bay == selected
              ? primary
              : Colors.white.withValues(alpha: taken ? 0.06 : 0.16),
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..color = bay == selected
              ? accent
              : Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = bay == selected ? 2.5 : 1,
      );
      taken ? _car(canvas, rect, bay) : _label(canvas, rect, bay);
    }
  }

  void _car(Canvas canvas, Rect bay, int index) {
    const paints = [
      Color(0xFF94A3B8),
      Color(0xFFF87171),
      Color(0xFFE2E8F0),
      Color(0xFF5EEAD4),
    ];
    final body = Rect.fromCenter(
      center: bay.center,
      width: bay.width * 0.62,
      height: bay.height * 0.82,
    );
    final glass = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(9)),
      Paint()..color = index == mine ? accent : paints[index % paints.length],
    );
    for (final (top, tall) in [(0.2, 0.16), (0.7, 0.12)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            body.left + body.width * 0.14,
            body.top + body.height * top,
            body.width * 0.72,
            body.height * tall,
          ),
          const Radius.circular(3),
        ),
        glass,
      );
    }
  }

  void _label(Canvas canvas, Rect rect, int bay) {
    final icon = lot.evBays.contains(bay)
        ? Icons.bolt_rounded
        : lot.accessibleBays.contains(bay)
        ? Icons.accessible_rounded
        : null;
    _text(
      canvas,
      rect.center.translate(0, icon == null ? 0 : 11),
      ParkingLot.bayLabel(bay).split('-').last,
      label.copyWith(color: bay == selected ? _onPrimary : Colors.white),
    );
    if (icon == null) return;
    _text(
      canvas,
      rect.center.translate(0, -11),
      String.fromCharCode(icon.codePoint),
      TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: 20,
        color: bay == selected ? _onPrimary : accent,
      ),
    );
  }

  Color get _onPrimary => isDark ? const Color(0xFF14151A) : Colors.white;

  void _text(Canvas canvas, Offset center, String value, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_LotPainter old) =>
      old.lot != lot ||
      old.bays.first != bays.first ||
      old.selected != selected ||
      old.mine != mine ||
      old.isDark != isDark;
}
