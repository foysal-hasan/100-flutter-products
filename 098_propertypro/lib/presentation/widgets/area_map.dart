import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';

/// Illustrated city map with a price pin for each home. Pan and zoom to look
/// around.
class AreaMap extends StatelessWidget {
  const AreaMap({
    super.key,
    required this.homes,
    required this.selectedId,
    required this.onSelected,
    this.savedIds = const {},
  });

  final List<Property> homes;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final Set<String> savedIds;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final view = constraints.biggest;
      final ordered = [
        ...homes,
      ]..sort((a, b) => a.id == selectedId ? 1 : (b.id == selectedId ? -1 : 0));
      return InteractiveViewer(
        constrained: false,
        minScale: 0.6,
        maxScale: 3,
        child: SizedBox(
          // Pins fill the visible part; the map continues around it.
          width: view.width / MapPainter.pinnedWidth,
          height: view.height / MapPainter.pinnedHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: MapPainter(
                    dark: Theme.of(context).brightness == Brightness.dark,
                    label: context.text.labelLarge!,
                  ),
                ),
              ),
              for (final h in ordered)
                Positioned(
                  left: h.x * view.width - 34,
                  top: h.y * view.height - 32,
                  child: _Pin(
                    home: h,
                    selected: h.id == selectedId,
                    saved: savedIds.contains(h.id),
                    onTap: () => onSelected(h.id),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.home,
    required this.selected,
    required this.saved,
    required this.onTap,
  });

  final Property home;
  final bool selected;
  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = selected
        ? context.colors.tertiary
        : home.isActive
        ? context.colors.primary
        : const Color(0xFF64748B);
    final foreground = selected
        ? context.colors.onTertiary
        : context.colors.onPrimary;
    return Semantics(
      button: true,
      label: '${home.title}, ${dollars(home.price)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                spacing: 3,
                children: [
                  if (saved)
                    Icon(Icons.favorite_rounded, size: 11, color: foreground),
                  Text(
                    shortPrice(home.price),
                    style: context.text.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(width: 2, height: 6, color: background),
          ],
        ),
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  const MapPainter({required this.dark, required this.label});

  /// Share of the painted map that holds the pins.
  static const pinnedWidth = 0.62;
  static const pinnedHeight = 0.86;

  final bool dark;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final land = dark ? const Color(0xFF1C2430) : const Color(0xFFEEF1EC);
    final road = dark ? const Color(0xFF2E3948) : Colors.white;
    final park = dark ? const Color(0xFF1F3A2F) : const Color(0xFFCFE5C6);
    final water = dark ? const Color(0xFF17395A) : const Color(0xFFB4D7EE);
    final block = dark ? const Color(0xFF232D3B) : const Color(0xFFE2E6DF);
    canvas.drawRect(Offset.zero & size, Paint()..color = land);
    // Drawn on a 100 by 100 grid covering the pinned part.
    final sx = size.width * pinnedWidth / 100;
    final sy = size.height * pinnedHeight / 100;
    Offset p(double x, double y) => Offset(x * sx, y * sy);
    Path curve(List<Offset> o) {
      final path = Path()..moveTo(o.first.dx, o.first.dy);
      for (var i = 1; i < o.length; i++) {
        final mid = (o[i - 1] + o[i]) / 2;
        path.quadraticBezierTo(o[i - 1].dx, o[i - 1].dy, mid.dx, mid.dy);
      }
      return path..lineTo(o.last.dx, o.last.dy);
    }

    for (var x = 4.0; x < 158; x += 11) {
      for (var y = 4.0; y < 114; y += 9) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromPoints(p(x, y), p(x + 8, y + 6)),
            const Radius.circular(3),
          ),
          Paint()..color = block,
        );
      }
    }
    for (final (x, y, w, h) in const [
      (6.0, 40.0, 22.0, 14.0),
      (44.0, 66.0, 18.0, 16.0),
      (44.0, 6.0, 16.0, 16.0),
      (110.0, 20.0, 30.0, 24.0),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(p(x, y), p(x + w, y + h)),
          const Radius.circular(22),
        ),
        Paint()..color = park,
      );
    }
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        curve([
          p(98, -4),
          p(90, 10),
          p(98, 26),
          p(92, 40),
          p(104, 52),
          p(100, 80),
          p(112, 120),
        ]),
        line(water, sx * 14),
      )
      ..drawPath(
        curve([p(-4, 60), p(20, 58), p(38, 46), p(66, 38), p(92, 42)]),
        line(water, sx * 3),
      );
    for (final points in [
      [p(-4, 34), p(30, 34), p(60, 30), p(94, 34), p(164, 40)],
      [p(-4, 88), p(40, 90), p(70, 80), p(164, 84)],
      [p(38, -4), p(38, 40), p(52, 70), p(50, 120)],
      [p(68, -4), p(66, 40), p(66, 120)],
      [p(-4, 12), p(40, 16), p(80, 10)],
    ]) {
      canvas.drawPath(curve(points), line(road, 7));
    }
    for (final (name, x, y) in const [
      ('ASHFORD HILL', 14.0, 11.0),
      ('LAKESIDE', 62.0, 27.0),
      ('OLD MILL', 38.0, 66.0),
      ('QUAYSIDE', 62.0, 81.0),
      ('MEADOW VALE', 10.0, 91.0),
    ]) {
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: name,
          style: label.copyWith(
            letterSpacing: 1.5,
            fontSize: 11,
            color: dark ? const Color(0xFF8FA3BC) : const Color(0xFF66758A),
          ),
        ),
      )..layout();
      text
        ..paint(canvas, p(x, y))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(MapPainter old) => old.dark != dark;
}
