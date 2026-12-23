import 'package:inkpad/core/core.dart';

/// Onboarding illustration: overlapping notes on a warm desk.
class NotesArt extends StatelessWidget {
  const NotesArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFACC15), Color(0xFFB45309)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => FittedBox(
          // Fills wide headers and stays complete on tall slides.
          fit: box.maxWidth > box.maxHeight ? BoxFit.cover : BoxFit.contain,
          clipBehavior: Clip.hardEdge,
          child: const SizedBox(
            width: 340,
            height: 380,
            child: Stack(
              children: [
                _Paper(
                  left: 26,
                  top: 34,
                  angle: -0.07,
                  color: Color(0xFFD0E7FB),
                  title: 'Lisbon',
                  lines: [
                    ('Book flights', true),
                    ('Reserve the flat', true),
                    ('Sintra tickets', false),
                  ],
                ),
                _Paper(
                  left: 150,
                  top: 96,
                  angle: 0.06,
                  color: Color(0xFFFFDDC2),
                  title: 'Lemon pasta',
                  lines: [('Two lemons', true), ('Basil', false)],
                ),
                _Paper(
                  left: 66,
                  top: 208,
                  angle: -0.02,
                  color: Color(0xFFFFFFFF),
                  title: 'Talk outline',
                  lines: [('One story', false), ('One number', false)],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Paper extends StatelessWidget {
  const _Paper({
    required this.left,
    required this.top,
    required this.angle,
    required this.color,
    required this.title,
    required this.lines,
  });

  final double left;
  final double top;
  final double angle;
  final Color color;
  final String title;
  final List<(String, bool)> lines;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF2B2413);
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 170,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 7,
            children: [
              Text(
                title,
                style: context.text.titleMedium?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final (text, done) in lines)
                Row(
                  spacing: 6,
                  children: [
                    Icon(
                      done
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 16,
                      color: const Color(0xFFCA8A04),
                    ),
                    Text(
                      text,
                      style: context.text.bodyMedium?.copyWith(
                        color: ink,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
