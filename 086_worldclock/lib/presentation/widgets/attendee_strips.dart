import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/meeting.dart';
import 'common.dart';

/// Availability of one attendee over the 24 hours of [day] in [home].
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.attendee,
    required this.home,
    required this.day,
    this.marker,
    this.duration = Duration.zero,
  });

  final Attendee attendee;
  final City home;

  /// Calendar day in [home].
  final DateTime day;

  /// UTC instant to point at.
  final DateTime? marker;

  /// Width of the marked range.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final midnight = home.toUtc(DateTime.utc(day.year, day.month, day.day));
    return SizedBox(
      height: 26,
      child: CustomPaint(
        size: const Size(double.infinity, 26),
        painter: _StripPainter(
          colors: [
            for (var half = 0; half < 48; half++)
              availabilityColor(
                attendee.person.availabilityAt(
                  attendee.city,
                  midnight.add(Duration(minutes: half * 30)),
                ),
              ),
          ],
          start: marker == null
              ? null
              : marker!.difference(midnight).inMinutes / 1440,
          width: duration.inMinutes / 1440,
          ink: context.colors.onSurface,
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  const _StripPainter({
    required this.colors,
    required this.start,
    required this.width,
    required this.ink,
  });

  final List<Color> colors;
  final double? start;
  final double width;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 4.0;
    final band = Rect.fromLTWH(0, inset, size.width, size.height - inset * 2);
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(band, const Radius.circular(6)));
    final step = size.width / colors.length;
    // Equal neighbours are painted as one rectangle to avoid visible seams.
    for (var from = 0; from < colors.length;) {
      var to = from + 1;
      while (to < colors.length && colors[to] == colors[from]) {
        to++;
      }
      canvas.drawRect(
        Rect.fromLTRB(from * step, band.top, to * step, band.bottom),
        Paint()..color = colors[from].withValues(alpha: 0.62),
      );
      from = to;
    }
    for (var h = 6; h < 24; h += 6) {
      final x = size.width * h / 24;
      canvas.drawLine(
        Offset(x, band.top),
        Offset(x, band.bottom),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..strokeWidth = 1,
      );
    }
    canvas.restore();
    if (start == null || start! < 0 || start! > 1) return;
    final box = Rect.fromLTWH(
      size.width * start!,
      1,
      (size.width * width).clamp(3.0, size.width),
      size.height - 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(4)),
      Paint()
        ..color = ink
        ..style = width == 0 ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.start != start || old.width != width || old.colors != colors;
}

/// One strip per attendee with the local time of the chosen slot.
class AttendeeStrips extends StatelessWidget {
  const AttendeeStrips({
    super.key,
    required this.people,
    required this.home,
    required this.start,
    required this.duration,
    required this.clock,
  });

  final List<Attendee> people;
  final City home;
  final DateTime start;
  final Duration duration;
  final String Function(DateTime wall) clock;

  @override
  Widget build(BuildContext context) {
    final day = home.timeAt(start);
    final fits = scoreSlot(people, start, duration).fits;
    return Column(
      children: [
        for (final (i, attendee) in people.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: attendee.person.name,
                          style: context.text.titleSmall,
                          children: [
                            TextSpan(
                              text: '  ${attendee.city.name}',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${Fmt.pattern('EEE', attendee.city.timeAt(start))} '
                      '${clock(attendee.city.timeAt(start))}',
                      style: context.text.titleSmall?.copyWith(
                        color: availabilityColor(fits[i]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                DayStrip(
                  attendee: attendee,
                  home: home,
                  day: day,
                  marker: start,
                  duration: duration,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
