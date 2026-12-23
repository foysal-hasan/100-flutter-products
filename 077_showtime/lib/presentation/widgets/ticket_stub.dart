import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import 'poster.dart';

/// Perforated ticket with entry code.
class TicketStub extends StatelessWidget {
  const TicketStub({
    super.key,
    required this.ticket,
    required this.movie,
    required this.cinema,
  });

  final Ticket ticket;
  final Movie movie;
  final Cinema? cinema;

  static const _ink = Color(0xFF1B1230);

  @override
  Widget build(BuildContext context) {
    final isUsable =
        !ticket.isCancelled && ticket.endsAt.isAfter(DateTime.now());
    return ClipPath(
      clipper: const _StubClipper(),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            SizedBox(
              height: 186,
              width: double.infinity,
              child: Poster(movie: movie, radius: 0),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: context.text.headlineSmall?.copyWith(color: _ink),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Fact('Date', Fmt.pattern('EEE d MMM', ticket.startsAt)),
                      _Fact('Time', Fmt.time(ticket.startsAt)),
                      _Fact('Screen', '${ticket.screen}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Fact('Seats', ticket.seats.join(', ')),
                      _Fact('Format', ticket.format),
                      _Fact('Cinema', cinema?.name ?? 'Closed'),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 148,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isUsable) ...[
                    CustomPaint(
                      size: const Size(230, 62),
                      painter: _BarcodePainter(ticket.code),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    isUsable
                        ? ticket.code
                        : ticket.isCancelled
                        ? 'Cancelled'
                        : 'Used, ${ticket.code}',
                    style: context.text.titleMedium?.copyWith(
                      color: isUsable ? _ink : const Color(0xFF7A7488),
                      letterSpacing: isUsable ? 3 : 0,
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

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.bodySmall?.copyWith(
            color: const Color(0xFF7A7488),
          ),
        ),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall?.copyWith(color: TicketStub._ink),
        ),
      ],
    ),
  );
}

/// Rounded card with a notch on each side and a dashed tear line.
class _StubClipper extends CustomClipper<Path> {
  const _StubClipper();

  static const _tear = 148.0;

  @override
  Path getClip(Size size) {
    final y = size.height - _tear;
    final holes = Path();
    for (final x in [0.0, size.width]) {
      holes.addOval(Rect.fromCircle(center: Offset(x, y), radius: 13));
    }
    for (var x = 24.0; x < size.width - 20; x += 12) {
      holes.addRect(Rect.fromLTWH(x, y - 1, 6, 2));
    }
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)),
      ),
      holes,
    );
  }

  @override
  bool shouldReclip(_StubClipper old) => false;
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final bits = [
      for (final unit in code.codeUnits)
        for (var b = 0; b < 8; b++) b == 7 || (unit >> b) & 1 == 1,
    ];
    final width = size.width / bits.length;
    for (final (i, isOn) in bits.indexed) {
      if (isOn) {
        canvas.drawRect(
          Rect.fromLTWH(i * width, 0, width * .82, size.height),
          Paint()..color = TicketStub._ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.code != code;
}
