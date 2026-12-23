import 'package:radiogarden/core/core.dart';

import '../../domain/station.dart';
import 'world_outline.dart';

/// Dotted world map, dark where it is night, with a pin per city.
class WorldMap extends StatefulWidget {
  const WorldMap({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
    this.height = 250,
  });

  final List<City> cities;
  final City? selected;
  final ValueChanged<City> onSelected;
  final double height;

  static const north = 80.0;
  static const south = -57.0;

  static double widthFor(double height) => height * 360 / (north - south);

  static Offset project(double latitude, double longitude, Size size) => Offset(
    (longitude + 180) / 360 * size.width,
    (north - latitude) / (north - south) * size.height,
  );

  @override
  State<WorldMap> createState() => _WorldMapState();
}

class _WorldMapState extends State<WorldMap> {
  ScrollController? _scroll;

  /// Opens centred on the selected city.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = WorldMap.widthFor(widget.height);
    final screen = MediaQuery.sizeOf(context).width;
    final centre = WorldMap.project(
      0,
      widget.selected?.longitude ?? 0,
      Size(width, widget.height),
    ).dx;
    _scroll ??= ScrollController(
      initialScrollOffset: (centre - screen / 2).clamp(
        0,
        (width - screen).clamp(0, width),
      ),
    );
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  void _select(Offset at, Size size) {
    City? nearest;
    var distance = 32.0;
    for (final city in widget.cities) {
      final d =
          (WorldMap.project(city.latitude, city.longitude, size) - at).distance;
      if (d < distance) {
        nearest = city;
        distance = d;
      }
    }
    if (nearest != null) widget.onSelected(nearest);
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(WorldMap.widthFor(widget.height), widget.height);
    return SizedBox(
      height: widget.height,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Semantics(
          label: 'World map with ${widget.cities.length} cities',
          child: GestureDetector(
            onTapUp: (d) => _select(d.localPosition, size),
            child: CustomPaint(
              size: size,
              painter: _MapPainter(
                cities: widget.cities,
                selected: widget.selected,
                hour: DateTime.now().toUtc().hour,
                day: context.colors.primary,
                night: context.colors.onSurfaceVariant.withValues(alpha: 0.32),
                pin: context.colors.tertiary,
                label: context.text.labelLarge!.copyWith(
                  color: context.colors.onTertiary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.cities,
    required this.selected,
    required this.hour,
    required this.day,
    required this.night,
    required this.pin,
    required this.label,
  });

  final List<City> cities;
  final City? selected;
  final int hour;
  final Color day;
  final Color night;
  final Color pin;
  final TextStyle label;

  /// Land positions on a 2.5 degree grid, computed once.
  static final List<(double, double)> _land = [
    for (var lat = WorldMap.south + 1; lat < WorldMap.north; lat += 2.5)
      for (var lng = -179.0; lng < 180; lng += 2.5)
        if (worldOutline.any((shape) => _contains(shape, lng, lat))) (lat, lng),
  ];

  static bool _contains(List<(double, double)> shape, double x, double y) {
    var isInside = false;
    for (var i = 0, j = shape.length - 1; i < shape.length; j = i++) {
      final (xi, yi) = shape[i];
      final (xj, yj) = shape[j];
      if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
        isInside = !isInside;
      }
    }
    return isInside;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sun = (12 - hour) * 15.0;
    for (final (lat, lng) in _land) {
      final apart = ((lng - sun + 540) % 360 - 180).abs();
      canvas.drawCircle(
        WorldMap.project(lat, lng, size),
        size.height * 0.0066,
        Paint()
          ..color = Color.lerp(day, night, ((apart - 70) / 40).clamp(0, 1))!,
      );
    }
    for (final city in cities) {
      final at = WorldMap.project(city.latitude, city.longitude, size);
      canvas
        ..drawCircle(at, 7, Paint()..color = pin.withValues(alpha: 0.28))
        ..drawCircle(at, 3.6, Paint()..color = pin);
    }
    final city = selected;
    if (city == null) return;
    final at = WorldMap.project(city.latitude, city.longitude, size);
    final text = TextPainter(
      text: TextSpan(text: city.id, style: label),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromCenter(
      center: at.translate(0, -26),
      width: text.width + 20,
      height: text.height + 10,
    );
    final paint = Paint()..color = pin;
    canvas
      ..drawCircle(at, 6, Paint()..color = Colors.white)
      ..drawCircle(at, 4, paint)
      ..drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(99)),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(at.dx - 6, box.bottom - 1)
          ..lineTo(at.dx + 6, box.bottom - 1)
          ..lineTo(at.dx, box.bottom + 7)
          ..close(),
        paint,
      );
    text
      ..paint(canvas, Offset(box.left + 10, box.top + 5))
      ..dispose();
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.selected != selected ||
      old.hour != hour ||
      old.day != day ||
      old.cities != cities;
}
