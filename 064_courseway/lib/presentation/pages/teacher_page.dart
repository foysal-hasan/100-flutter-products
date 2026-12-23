import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../cubits/profile_cubit.dart';
import '../learn_context.dart';
import '../widgets/course_tile.dart';

class TeacherPage extends StatelessWidget {
  const TeacherPage({super.key, required this.teacher});

  final Teacher teacher;

  @override
  Widget build(BuildContext context) {
    final courses = context
        .watchAll<Course>()
        .where((c) => c.teacherId == teacher.id)
        .toList();
    final ratings = context.watchRatings;
    final rated = [for (final c in courses) ?ratings[c.id]];
    final average = rated.isEmpty
        ? null
        : rated.reduce((a, b) => a + b) / rated.length;
    final follows = context.watchProfile.following.contains(teacher.id);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Row(
            spacing: 18,
            children: [
              Avatar(teacher.name, size: 84),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teacher.name, style: context.text.headlineSmall),
                    Text(
                      teacher.role,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            teacher.bio,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'Courses', value: '${courses.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Rating',
                  value: average?.toStringAsFixed(1) ?? '-',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Learners',
                  value: Fmt.compact(
                    courses.fold(0, (sum, c) => sum + c.learners),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          (follows ? OutlinedButton.icon : FilledButton.icon)(
            onPressed: () => context.read<ProfileCubit>().change(
              (p) => p.toggleFollow(teacher.id),
            ),
            icon: Icon(
              follows
                  ? Icons.notifications_active_rounded
                  : Icons.notification_add_outlined,
              size: 20,
            ),
            label: Text(follows ? 'Following' : 'Follow for updates'),
          ),
          const SectionHeader('Courses'),
          for (final course in courses) CourseTile(course: course),
        ],
      ),
    );
  }
}
