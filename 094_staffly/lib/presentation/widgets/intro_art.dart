import 'package:staffly/core/core.dart';

/// Connected team portraits with presence dots, for onboarding and sign-in.
class TeamArt extends StatelessWidget {
  const TeamArt({super.key});

  static const _people = [
    ('Imogen Hart', 0.5, 0.18, 1.25, Color(0xFF34D399)),
    ('Keiko Arata', 0.2, 0.45, 1.0, Color(0xFF60A5FA)),
    ('Alex Morgan', 0.5, 0.52, 1.1, Color(0xFF34D399)),
    ('Zahra Karim', 0.8, 0.45, 1.0, Color(0xFFFBBF24)),
    ('Rafael Couto', 0.32, 0.82, 0.9, Color(0xFF34D399)),
    ('Noor Haddad', 0.68, 0.82, 0.9, Color(0xFF60A5FA)),
  ];

  static const _links = [(0, 1), (0, 2), (0, 3), (2, 4), (2, 5)];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4C1D95), Color(0xFF8B5CF6)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final unit = (box.maxHeight * 0.17).clamp(30.0, 72.0);
          Offset at(int i) => Offset(
            _people[i].$2 * box.maxWidth,
            _people[i].$3 * box.maxHeight,
          );
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _LinkPainter([
                    for (final (a, b) in _links) (at(a), at(b)),
                  ]),
                ),
              ),
              for (final (i, (name, _, _, scale, dot)) in _people.indexed)
                Positioned(
                  left: at(i).dx - unit * scale / 2,
                  top: at(i).dy - unit * scale / 2,
                  child: _Portrait(name: name, size: unit * scale, dot: dot),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.name, required this.size, required this.dot});

  final String name;
  final double size;
  final Color dot;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Avatar(name, size: size - 6),
      ),
      Positioned(
        right: 0,
        bottom: 0,
        child: Container(
          width: size * 0.28,
          height: size * 0.28,
          decoration: BoxDecoration(
            color: dot,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
        ),
      ),
    ],
  );
}

class _LinkPainter extends CustomPainter {
  const _LinkPainter(this.links);

  final List<(Offset, Offset)> links;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (final (from, to) in links) {
      final middle = (from.dy + to.dy) / 2;
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(from.dx, middle, to.dx, middle, to.dx, to.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LinkPainter old) => old.links != links;
}
