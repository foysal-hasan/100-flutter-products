import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/orbits.dart';
import '../../domain/planet.dart';
import 'target_page.dart';

/// The planets on their orbits, seen from above the north pole of the Sun.
class OrreryPage extends StatefulWidget {
  const OrreryPage({super.key});

  @override
  State<OrreryPage> createState() => _OrreryPageState();
}

class _OrreryPageState extends State<OrreryPage> {
  final _today = DateTime.now().dateOnly;

  /// Days from today.
  double _offset = 0;
  bool _outer = false;

  @override
  Widget build(BuildContext context) {
    final planets = context.watch<CollectionCubit<Planet>>().items;
    final date = _today.add(Duration(days: _offset.round()));
    final span = _outer ? 3650.0 : 365.0;
    final shown = _outer
        ? planets.where((p) => p.distanceAu > 5).toList()
        : planets.where((p) => p.distanceAu < 2).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Orbits')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Inner planets')),
              ButtonSegment(value: true, label: Text('Outer planets')),
            ],
            selected: {_outer},
            onSelectionChanged: (s) => setState(() {
              _outer = s.first;
              _offset = _offset.clamp(-365.0, 365.0);
            }),
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: _OrbitPainter(
                planets: shown,
                date: date,
                label: context.text.labelMedium!.copyWith(
                  color: context.colors.onSurface,
                ),
                orbit: context.colors.onSurface.withValues(alpha: 0.2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(Fmt.date(date), style: context.text.headlineSmall),
              ),
              TextButton(
                onPressed: () => setState(() => _offset = 0),
                child: const Text('Today'),
              ),
            ],
          ),
          Slider(
            value: _offset.clamp(-span, span),
            min: -span,
            max: span,
            onChanged: (v) => setState(() => _offset = v),
          ),
          Text(
            _outer
                ? 'Drag through ten years each way. Neptune barely moves.'
                : 'Drag through a year each way. Mercury laps everyone.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in shown)
                if (!p.isEarth)
                  ActionChip(
                    avatar: CircleAvatar(backgroundColor: Color(p.color)),
                    label: Text(p.name),
                    onPressed: () =>
                        context.push<void>(TargetPage(targetId: p.targetId)),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.planets,
    required this.date,
    required this.label,
    required this.orbit,
  });

  final List<Planet> planets;
  final DateTime date;
  final TextStyle label;
  final Color orbit;

  @override
  void paint(Canvas canvas, Size size) {
    if (planets.isEmpty) return;
    final c = size.center(Offset.zero);
    final reach = planets.map((p) => p.distanceAu).reduce(max) * 1.16;
    final scale = size.width / 2 / reach;
    Offset at(Vector v) => c + Offset(v.x, -v.y) * scale;
    canvas
      ..drawCircle(
        c,
        26,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFFE08A), Color(0x00FBBF24)],
          ).createShader(Rect.fromCircle(center: c, radius: 26)),
      )
      ..drawCircle(c, 8, Paint()..color = const Color(0xFFFFD45E));
    for (final p in planets) {
      final path = Path();
      for (var i = 0; i <= 90; i++) {
        final t = date.add(Duration(hours: (p.yearDays * 24 * i / 90).round()));
        final o = at(heliocentric(p.id, t));
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = orbit,
      );
      final o = at(heliocentric(p.id, date));
      final r = p.diameterKm > 40000 ? 10.0 : 7.0;
      canvas
        ..drawCircle(
          o,
          r * 1.7,
          Paint()..color = Color(p.color).withValues(alpha: 0.25),
        )
        ..drawCircle(o, r, Paint()..color = Color(p.color));
      final text = TextPainter(
        text: TextSpan(text: p.name, style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, o + Offset(-text.width / 2, r + 6))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.date != date || old.planets != planets;
}
