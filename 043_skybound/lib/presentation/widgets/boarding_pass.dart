import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/flight.dart';
import '../../domain/status.dart';
import '../flyer_context.dart';
import 'flight_card.dart';

class BoardingPass extends StatelessWidget {
  const BoardingPass({
    super.key,
    required this.booking,
    required this.date,
    required this.flight,
    required this.passenger,
    required this.seat,
  });

  final Booking booking;
  final DateTime date;
  final Flight flight;
  final Passenger passenger;
  final String seat;

  @override
  Widget build(BuildContext context) {
    final status = FlightStatus.of(flight, date, DateTime.now());
    return ClipPath(
      clipper: const _TicketClipper(notch: 372),
      child: ColoredBox(
        color: context.colors.surfaceContainerLow,
        child: Column(
          children: [
            SizedBox(
              height: 372,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AirlineMark(flight),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            flight.airline,
                            style: context.text.titleMedium,
                          ),
                        ),
                        Text(flight.number, style: context.text.titleSmall),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        _Code(flight.from, flight.origin.city),
                        const Expanded(
                          child: Icon(
                            Icons.flight_takeoff_rounded,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                        _Code(flight.to, flight.destination.city, isEnd: true),
                      ],
                    ),
                    const Spacer(),
                    _FieldRow([
                      _Field('Passenger', passenger.name, flex: 2),
                      _Field('Class', booking.cabin.label),
                    ]),
                    const SizedBox(height: 16),
                    _FieldRow([
                      _Field('Date', Fmt.dayMonth(date)),
                      _Field('Boards', clockOf(flight.departs - 45)),
                      _Field('Departs', clockOf(flight.departs)),
                    ]),
                    const SizedBox(height: 16),
                    _FieldRow([
                      _Field('Terminal', status.terminal),
                      _Field('Gate', status.gate, isStrong: true),
                      _Field('Seat', seat, isStrong: true),
                    ]),
                  ],
                ),
              ),
            ),
            const _Perforation(),
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                spacing: 10,
                children: [
                  Semantics(
                    label: 'Barcode for booking ${booking.id}',
                    child: CustomPaint(
                      size: const Size(double.infinity, 84),
                      painter: _BarcodePainter(
                        '${booking.id}${flight.id}$seat${passenger.name}',
                      ),
                    ),
                  ),
                  Text(
                    '${booking.id}${booking.hasPriority ? '   PRIORITY' : ''}',
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.black,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.code, this.city, {this.isEnd = false});

  final String code;
  final String city;
  final bool isEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: isEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(code, style: context.text.displaySmall),
      Text(
        city,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class _FieldRow extends StatelessWidget {
  const _FieldRow(this.fields);

  final List<_Field> fields;

  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: fields);
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.flex = 1, this.isStrong = false});

  final String label;
  final String value;
  final int flex;
  final bool isStrong;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: isStrong
              ? context.text.titleLarge?.copyWith(color: context.colors.primary)
              : context.text.titleSmall,
        ),
      ],
    ),
  );
}

class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var i = 0; i < constraints.maxWidth ~/ 10; i++)
          Container(
            width: 5,
            height: 1.5,
            color: context.colors.outlineVariant,
          ),
      ],
    ),
  );
}

/// Rounded ticket with a half-circle cut on both sides at [notch].
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.notch});

  final double notch;

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
    ),
    Path()
      ..addOval(Rect.fromCircle(center: Offset(0, notch), radius: 13))
      ..addOval(Rect.fromCircle(center: Offset(size.width, notch), radius: 13)),
  );

  @override
  bool shouldReclip(_TicketClipper old) => old.notch != notch;
}

/// Decorative bar pattern derived from the booking data.
class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final widths = [
      for (final c in data.codeUnits)
        for (var bit = 0; bit < 6; bit += 2) 1 + (c >> bit & 3),
    ];
    final unit = size.width / widths.fold<int>(0, (s, w) => s + w);
    final paint = Paint()..color = Colors.black;
    var x = 0.0;
    for (final (i, width) in widths.indexed) {
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, width * unit, size.height), paint);
      }
      x += width * unit;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.data != data;
}
