import 'package:classmate/core/core.dart';

/// Onboarding illustration: a small timetable with a marked lesson.
class TimetableArtwork extends StatelessWidget {
  const TimetableArtwork({super.key, this.compact = false});

  final bool compact;

  static const _blocks = [
    (0, 0.02, 0.26, Color(0xFF2563EB), 'Calc'),
    (0, 0.44, 0.22, Color(0xFF059669), 'CS'),
    (1, 0.14, 0.30, Color(0xFF7C3AED), 'Physics'),
    (1, 0.62, 0.24, Color(0xFFDC2626), 'Spanish'),
    (2, 0.02, 0.26, Color(0xFF2563EB), 'Calc'),
    (2, 0.36, 0.28, Color(0xFFDB2777), 'Lit'),
    (3, 0.20, 0.34, Color(0xFF059669), 'CS'),
    (3, 0.68, 0.26, Color(0xFFD97706), 'History'),
  ];

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(28),
    ),
    padding: EdgeInsets.all(compact ? 14 : 22),
    child: LayoutBuilder(
      builder: (context, box) {
        final column = box.maxWidth / 4;
        final height = box.maxHeight - 26;
        return Stack(
          children: [
            for (final (i, day) in const ['Mon', 'Tue', 'Wed', 'Thu'].indexed)
              Positioned(
                left: i * column,
                width: column,
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            for (final (day, top, size, color, label) in _blocks)
              Positioned(
                left: day * column + 4,
                width: column - 8,
                top: 26 + top * height,
                height: size * height,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 5, 4, 0),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    label,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: context.text.labelMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// Onboarding illustration: what is needed in the final exam.
class GradeArtwork extends StatelessWidget {
  const GradeArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(28),
    ),
    alignment: Alignment.center,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProgressRing(
            value: 0.92,
            size: 170,
            thickness: 18,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('3.68', style: context.text.displaySmall),
                Text('GPA', style: context.text.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 22),
          AppCard(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Icon(
                  Icons.flag_rounded,
                  size: 20,
                  color: context.colors.tertiary,
                ),
                Flexible(
                  child: Text(
                    '84% in the final keeps your A-',
                    style: context.text.titleSmall,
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
