import 'package:railmate/core/core.dart';

import '../../domain/network.dart';

/// Schematic map of all lines. Stations on [highlight] stand out and the rest
/// fades; tapping a station calls [onSelected].
class NetworkMap extends StatelessWidget {
  const NetworkMap({
    super.key,
    required this.stations,
    required this.lines,
    this.selected,
    this.highlight = const [],
    this.highlightColors = const [],
    this.onSelected,
    this.showNames = true,
  });

  final List<Station> stations;
  final List<RailLine> lines;
  final String? selected;

  /// Station ids along a journey, in order.
  final List<String> highlight;

  /// Line colour of each highlighted section, one less than [highlight].
  final List<Color> highlightColors;
  final ValueChanged<Station>? onSelected;
  final bool showNames;

  static const _aspect = 0.98;
  static const _hitRadius = 30.0;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _aspect,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: onSelected == null
              ? null
              : (details) {
                  Station? nearest;
                  var best = _hitRadius;
                  for (final s in stations) {
                    final distance =
                        (_MapPainter.place(s, size) - details.localPosition)
                            .distance;
                    if (distance < best) {
                      best = distance;
                      nearest = s;
                    }
                  }
                  if (nearest != null) onSelected!(nearest);
                },
          child: Semantics(
            label: 'Rail network with ${stations.length} stations',
            child: CustomPaint(
              size: size,
              painter: _MapPainter(
                stations: {for (final s in stations) s.id: s},
                lines: lines,
                selected: selected,
                highlight: highlight,
                highlightColors: highlightColors,
                showNames: showNames,
                ink: context.colors.onSurface,
                paper: context.colors.surfaceContainerLow,
                accent: context.colors.primary,
                label: context.text.labelMedium!,
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.stations,
    required this.lines,
    required this.selected,
    required this.highlight,
    required this.highlightColors,
    required this.showNames,
    required this.ink,
    required this.paper,
    required this.accent,
    required this.label,
  });

  final Map<String, Station> stations;
  final List<RailLine> lines;
  final String? selected;
  final List<String> highlight;
  final List<Color> highlightColors;
  final bool showNames;
  final Color ink;
  final Color paper;
  final Color accent;
  final TextStyle label;

  static Offset place(Station s, Size size) => Offset(
    size.width * (0.07 + s.x / 10 * 0.86),
    size.height * (0.03 + s.y / 9 * 0.92),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final isFocused = highlight.isNotEmpty;
    final width = size.width * 0.018;
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;

    final sections = <String, int>{};
    for (final line in lines) {
      final color = Color(line.color);
      final paint = stroke(isFocused ? color.withValues(alpha: 0.18) : color);
      for (var i = 1; i < line.stationIds.length; i++) {
        final a = stations[line.stationIds[i - 1]];
        final b = stations[line.stationIds[i]];
        if (a == null || b == null) continue;
        // Lines that share track run side by side.
        final key = ([a.id, b.id]..sort()).join();
        final lane = sections.update(key, (n) => n + 1, ifAbsent: () => 0);
        final from = place(a, size);
        final to = place(b, size);
        final direction = (to - from) / (to - from).distance;
        final shift =
            Offset(-direction.dy, direction.dx) * (lane * width * 1.3);
        canvas.drawLine(from + shift, to + shift, paint);
      }
    }
    for (var i = 1; i < highlight.length; i++) {
      final a = stations[highlight[i - 1]];
      final b = stations[highlight[i]];
      if (a == null || b == null) continue;
      canvas.drawLine(
        place(a, size),
        place(b, size),
        stroke(i - 1 < highlightColors.length ? highlightColors[i - 1] : accent)
          ..strokeWidth = width * 1.5,
      );
    }
    for (final station in stations.values) {
      final at = place(station, size);
      final served = lines.where((l) => l.stationIds.contains(station.id));
      final isHub = served.length > 1;
      final isFaded = isFocused && !highlight.contains(station.id);
      final isSelected = station.id == selected;
      final radius = width * (isHub ? 1.35 : 0.95);
      if (isSelected) {
        canvas.drawCircle(
          at,
          radius * 2.6,
          Paint()..color = accent.withValues(alpha: 0.22),
        );
      }
      canvas
        ..drawCircle(at, radius, Paint()..color = isSelected ? accent : paper)
        ..drawCircle(
          at,
          radius,
          Paint()
            ..color = ink.withValues(alpha: isFaded ? 0.22 : 1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = width * 0.5,
        );
      if (showNames && !isFaded) {
        _name(canvas, size, station, at, radius, isStrong: isHub || isSelected);
      }
    }
  }

  void _name(
    Canvas canvas,
    Size size,
    Station station,
    Offset at,
    double radius, {
    required bool isStrong,
  }) {
    final style = label.copyWith(
      fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
    );
    TextPainter layout(TextStyle style) => TextPainter(
      text: TextSpan(text: station.name, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final painter = layout(style.copyWith(color: ink));
    // An outline in the paper colour keeps names readable next to lines.
    final halo = layout(
      TextStyle(
        fontFamily: style.fontFamily,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        letterSpacing: style.letterSpacing,
        height: style.height,
        foreground: Paint()
          ..color = paper
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      ),
    );
    final w = painter.width;
    final h = painter.height;
    final gap = radius + 6;
    final offset = switch (station.label) {
      LabelSide.right => Offset(at.dx + gap, at.dy - h / 2),
      LabelSide.left => Offset(at.dx - gap - w, at.dy - h / 2),
      LabelSide.above => Offset(at.dx - w / 2, at.dy - gap - h),
      LabelSide.below => Offset(at.dx - w / 2, at.dy + gap),
      LabelSide.belowLeft => Offset(at.dx - w - 2, at.dy + gap - 2),
    };
    final clamped = Offset(
      offset.dx.clamp(0, size.width - w),
      offset.dy.clamp(0, size.height - h),
    );
    halo.paint(canvas, clamped);
    painter.paint(canvas, clamped);
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.stations != stations ||
      old.lines != lines ||
      old.selected != selected ||
      old.highlight != highlight ||
      old.ink != ink;
}
