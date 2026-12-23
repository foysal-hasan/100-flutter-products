import 'dart:math' as math;

import 'package:splitly/core/core.dart';

/// A bill cut into four slices, each with its owner.
class SplitBillArtwork extends StatelessWidget {
  const SplitBillArtwork({super.key});

  static const _people = [
    ('Priya', Color(0xFFFFB3A7)),
    ('Marco', Color(0xFFA8E6CF)),
    ('Elin', Color(0xFFFFE08A)),
    ('You', Color(0xFFFFFFFF)),
  ];

  @override
  Widget build(BuildContext context) => _Backdrop(
    child: SizedBox.square(
      dimension: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(216),
            painter: _SlicePainter([for (final p in _people) p.$2]),
          ),
          for (final (i, (name, color)) in _people.indexed)
            Align(
              alignment: Alignment(
                i == 0 || i == 1 ? 0.92 : -0.92,
                i == 1 || i == 2 ? 0.86 : -0.86,
              ),
              child: _Tag(name: name, color: color),
            ),
        ],
      ),
    ),
  );
}

/// Sign-in header version of the bill.
class SplitlyAuthArtwork extends StatelessWidget {
  const SplitlyAuthArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Backdrop(
    child: CustomPaint(
      size: const Size.square(128),
      painter: _SlicePainter([for (final p in SplitBillArtwork._people) p.$2]),
    ),
  );
}

/// Onboarding scene: many debts becoming one payment.
class SimplifyArtwork extends StatelessWidget {
  const SimplifyArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Backdrop(
    colors: const [Color(0xFFFF8F8D), Color(0xFFD94C62)],
    child: SizedBox(
      width: 280,
      child: Column(
        spacing: 12,
        children: [
          for (final (text, amount, isStruck) in const [
            ('Tess to Jonas', r'$24.00', true),
            ('Jonas to you', r'$24.00', true),
            ('Tess to you', r'$61.50', true),
            ('Tess to you', r'$85.50', false),
          ])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: isStruck
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: context.text.titleSmall?.copyWith(
                        color: isStruck
                            ? Colors.white
                            : const Color(0xFF2B2140),
                        decoration: isStruck
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    amount,
                    style: context.text.titleMedium?.copyWith(
                      color: isStruck ? Colors.white : const Color(0xFF0B8262),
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

class _Backdrop extends StatelessWidget {
  const _Backdrop({
    required this.child,
    this.colors = const [Color(0xFF8E7BFF), Color(0xFF5140C9)],
  });

  final Widget child;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(32),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(padding: const EdgeInsets.all(18), child: child),
        ),
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
    decoration: BoxDecoration(
      color: const Color(0xFF2B2140),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        CircleAvatar(radius: 9, backgroundColor: color),
        Text(
          name,
          style: context.text.labelLarge?.copyWith(color: Colors.white),
        ),
      ],
    ),
  );
}

/// Pie of four slices pushed apart, with a coin rim.
class _SlicePainter extends CustomPainter {
  const _SlicePainter(this.colors);

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width * 0.42;
    final sweep = math.pi * 2 / colors.length;
    for (final (i, color) in colors.indexed) {
      final start = -math.pi / 2 + i * sweep;
      final middle = start + sweep / 2;
      final at =
          centre +
          Offset(math.cos(middle), math.sin(middle)) * size.width * 0.055;
      final rect = Rect.fromCircle(center: at, radius: radius);
      canvas
        ..drawArc(
          rect.translate(0, size.width * 0.03),
          start,
          sweep,
          true,
          Paint()..color = const Color(0x40170B4F),
        )
        ..drawArc(rect, start, sweep, true, Paint()..color = color)
        ..drawArc(
          Rect.fromCircle(center: at, radius: radius * 0.82),
          start + 0.12,
          sweep - 0.24,
          false,
          Paint()
            ..color = const Color(0x332B2140)
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * 0.016,
        );
    }
  }

  @override
  bool shouldRepaint(_SlicePainter old) => false;
}
