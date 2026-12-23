import 'package:calmspace/core/core.dart';

import '../../domain/course.dart';
import '../../domain/meditation.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/course_card.dart';
import '../widgets/session_card.dart';

class GuidePage extends StatelessWidget {
  const GuidePage({super.key, required this.guide});

  final Guide guide;

  @override
  Widget build(BuildContext context) {
    final sessions = [
      for (final m in context.watch<CollectionCubit<Meditation>>().items)
        if (m.guide == guide.name) m,
    ];
    final courses = [
      for (final c in context.watch<CollectionCubit<Course>>().items)
        if (c.guide == guide.name) c,
    ];
    final sittings = context.watchSittings();
    final ids = {for (final m in sessions) m.id};
    final minutes = sittings
        .where((s) => ids.contains(s.meditationId))
        .fold<int>(0, (sum, s) => sum + s.minutes);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Center(
            child: Avatar(guide.name, size: 96, color: Color(guide.color)),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            guide.name,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          Text(
            guide.style,
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            guide.bio,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          if (minutes > 0) ...[
            const SizedBox(height: Gap.lg),
            Center(
              child: Pill(
                'You have sat $minutes min together',
                icon: Icons.spa_outlined,
              ),
            ),
          ],
          if (courses.isNotEmpty) ...[
            const SectionHeader('Courses'),
            for (final course in courses)
              CourseCard(CourseProgress(course, sittings, DateTime.now())),
          ],
          SectionHeader('${sessions.length} sessions'),
          for (final session in sessions) SessionRow(session),
        ],
      ),
    );
  }
}
