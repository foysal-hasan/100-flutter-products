import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import 'certificate_view.dart';
import 'course_cover.dart';

class _Panel extends StatelessWidget {
  const _Panel({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: 290, child: child),
      ),
    ),
  );
}

/// Course covers on a shelf.
class ShelfArtwork extends StatelessWidget {
  const ShelfArtwork({super.key, required this.courses});

  /// Six courses, three per shelf.
  final List<Course> courses;

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFF0B4F4A),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in const [0, 3]) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, course) in courses.skip(row).take(3).indexed)
                CourseCover(
                  course: course,
                  width: 82,
                  height: i == 1 ? 118 : 108,
                ),
            ],
          ),
          Container(
            height: 10,
            margin: const EdgeInsets.only(bottom: 26),
            decoration: BoxDecoration(
              color: const Color(0xFFEA9A3E),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A week with study days marked.
class PlanArtwork extends StatelessWidget {
  const PlanArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFFF6DDBB),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        for (final (day, title, minutes) in const [
          ('Mon', 'Lists and loops', 15),
          ('Wed', 'Functions', 8),
          ('Fri', 'Dictionaries', 7),
        ])
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F766E),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    day,
                    style: context.text.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: context.text.titleMedium?.copyWith(
                      color: const Color(0xFF1E2B2A),
                    ),
                  ),
                ),
                Text(
                  '$minutes min',
                  style: context.text.bodyMedium?.copyWith(
                    color: const Color(0xFF5B6B69),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class CertificateArtwork extends StatelessWidget {
  const CertificateArtwork({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFFCFE3DF),
    child: CertificateView(
      name: 'Your name here',
      course: course,
      teacher: 'Ines Calder',
      issued: 'Soon',
      code: 'CW',
    ),
  );
}

class AuthArtwork extends StatelessWidget {
  const AuthArtwork({super.key, required this.courses});

  final List<Course> courses;

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFF0B4F4A),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 12,
      children: [
        for (final course in courses.take(4))
          CourseCover(course: course, width: 60, height: 84),
      ],
    ),
  );
}
