import 'dart:math' as math;

import 'package:campnest/core/core.dart';

import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../pages/site_page.dart';
import 'bits.dart';
import 'camp_scene.dart';

/// Illustrated region map with price pins and a card for the selected site.
class RegionMap extends StatefulWidget {
  const RegionMap({super.key, required this.sites, this.dates});

  final List<Campsite> sites;
  final StayDates? dates;

  @override
  State<RegionMap> createState() => _RegionMapState();
}

class _RegionMapState extends State<RegionMap> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final site =
        widget.sites.where((s) => s.id == _selected).firstOrNull ??
        widget.sites.firstOrNull;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _RegionPainter(
                dark: Theme.of(context).brightness == Brightness.dark,
                label: context.text.labelLarge!,
              ),
            ),
          ),
          for (final s in widget.sites)
            Positioned(
              left: (s.x * box.maxWidth - 26).clamp(4, box.maxWidth - 58),
              top: 14 + s.y * (box.maxHeight - 170),
              child: _Pin(
                label: cents(s.priceCents),
                name: s.name,
                selected: s.id == site?.id,
                onTap: () => setState(() => _selected = s.id),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              onTap: site == null
                  ? null
                  : () => context.push<void>(
                      SitePage(siteId: site.id, dates: widget.dates),
                    ),
              child: site == null
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('No campsites match your filters.'),
                    )
                  : RowTile(
                      leading: SizedBox(
                        width: 72,
                        height: 60,
                        child: CampScene(
                          region: site.region,
                          seed: site.id.hashCode % 97,
                          radius: 12,
                        ),
                      ),
                      title: site.name,
                      subtitle: site.region,
                      trailing: Text(
                        cents(site.priceCents),
                        style: context.text.titleLarge,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.label,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$name, $label',
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? context.colors.primary
              : context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(99),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: context.text.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? context.colors.onPrimary : null,
          ),
        ),
      ),
    ),
  );
}

class _RegionPainter extends CustomPainter {
  const _RegionPainter({required this.dark, required this.label});

  final bool dark;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Color tone(int light, int night) => Color(dark ? night : light);
    final sea = Paint()..color = tone(0xFFA9CFD8, 0xFF1B3A45);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = tone(0xFFE8E3C6, 0xFF262719),
      );
    void area(double x, double y, double rx, double ry, Color color) {
      final path = Path();
      for (var i = 0; i <= 60; i++) {
        final a = i / 60 * math.pi * 2;
        final r = 1 + 0.1 * math.sin(a * 3 + x * 9) + 0.06 * math.sin(a * 5);
        final p = Offset(
          (x + rx * r * math.cos(a)) * w,
          (y + ry * r * math.sin(a)) * h,
        );
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, Paint()..color = color);
    }

    area(0.16, 0.38, 0.24, 0.2, tone(0xFFB9CCA0, 0xFF25371F));
    area(0.7, 0.12, 0.28, 0.15, tone(0xFFD3D3CC, 0xFF33363A));
    area(0.6, 0.78, 0.36, 0.13, tone(0xFFE5BE9C, 0xFF4A2F22));
    area(0.36, 0.3, 0.13, 0.11, tone(0xFFD5DDA2, 0xFF35401F));
    final coast = Path()..moveTo(w, 0);
    for (var i = 0; i <= 30; i++) {
      final t = i / 30;
      coast.lineTo(
        w * (0.95 - 0.04 * math.sin(t * 7) - 0.03 * math.sin(t * 17)),
        h * t,
      );
    }
    canvas.drawPath(
      coast
        ..lineTo(w, h)
        ..close(),
      sea,
    );
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * 0.62, h * 0.12)
          ..cubicTo(w * 0.5, h * 0.3, w * 0.7, h * 0.4, w * 0.5, h * 0.5)
          ..cubicTo(w * 0.3, h * 0.58, w * 0.1, h * 0.58, -10, h * 0.66),
        Paint()
          ..color = sea.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.64, h * 0.11),
          width: w * 0.16,
          height: h * 0.05,
        ),
        sea,
      );
    for (final (name, x, y) in const [
      ('Hollow Forest', 0.16, 0.24),
      ('High Lakes', 0.66, 0.03),
      ('Willow River', 0.3, 0.6),
      ('Red Plateau', 0.36, 0.74),
      ('Merrow Coast', 0.76, 0.52),
      ('Green Vale', 0.42, 0.18),
    ]) {
      final painter = TextPainter(
        text: TextSpan(
          text: name,
          style: label.copyWith(
            color: tone(0x99463A20, 0x99E9DFC4),
            fontStyle: FontStyle.italic,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter
        ..paint(canvas, Offset(x * w - painter.width / 2, y * h))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_RegionPainter old) => old.dark != dark;
}
