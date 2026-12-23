import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../../domain/enrolment.dart';
import '../../domain/study_log.dart';
import '../learn_context.dart';
import '../widgets/course_cover.dart';
import 'certificate_page.dart';
import 'course_page.dart';
import 'learn_settings_page.dart';
import 'teacher_page.dart';

/// Certificates, study time and followed teachers.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AccountCubit>().state.user?.name ?? 'You';
    final learning = context.watchLearning;
    final stats = context.watchStats;
    final certified = learning.where((c) => c.$2.isCertified).toList()
      ..sort((a, b) => b.$2.certifiedAt!.compareTo(a.$2.certifiedAt!));
    final lessons = learning.fold(0, (sum, c) => sum + c.$2.completed.length);
    final following = context.watchProfile.following;
    final teachers = context
        .watchAll<Teacher>()
        .where((t) => following.contains(t.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const LearnSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            spacing: 16,
            children: [
              Avatar(name, size: 64),
              Expanded(child: Text(name, style: context.text.headlineSmall)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'Lessons', value: '$lessons'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Minutes',
                  value: '${stats.totalMinutes}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Certificates',
                  value: '${certified.length}',
                ),
              ),
            ],
          ),
          const SectionHeader('Certificates'),
          if (certified.isEmpty)
            Text(
              'Finish the lessons, the project and the quiz of a course to '
              'earn one.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            for (final (course, enrolment) in certified)
              _CertificateRow(course: course, enrolment: enrolment),
          const SectionHeader('Study time, last 8 weeks'),
          _Weeks(stats: stats),
          const SectionHeader('Time per course'),
          _CourseTime(stats: stats),
          if (teachers.isNotEmpty) ...[
            const SectionHeader('Teachers you follow'),
            Card(
              child: Column(
                children: [
                  for (final teacher in teachers)
                    ListTile(
                      onTap: () =>
                          context.push<void>(TeacherPage(teacher: teacher)),
                      leading: Avatar(teacher.name, size: 40),
                      title: Text(teacher.name),
                      subtitle: Text(teacher.role),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CertificateRow extends StatelessWidget {
  const _CertificateRow({required this.course, required this.enrolment});

  final Course course;
  final Enrolment enrolment;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(CertificatePage(courseId: course.id)),
      child: Row(
        spacing: 14,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: 38,
            color: context.colors.tertiary,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.title, style: context.text.titleMedium),
                Text(
                  '${Fmt.date(enrolment.certifiedAt!)}, quiz '
                  '${Fmt.percent(enrolment.bestScore ?? 0)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

class _Weeks extends StatelessWidget {
  const _Weeks({required this.stats});

  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final monday = mondayOf(DateTime.now());
    final weeks = [for (var i = 7; i >= 0; i--) daysBefore(monday, i * 7)];
    return AppCard(
      child: BarChart(
        height: 140,
        highlight: 7,
        format: (v) => v == 0 ? '' : '${v.round()}',
        points: [
          for (final week in weeks)
            ChartPoint(
              week == monday ? 'Now' : Fmt.pattern('d/M', week),
              stats.minutesInWeek(week).toDouble(),
            ),
        ],
      ),
    );
  }
}

class _CourseTime extends StatelessWidget {
  const _CourseTime({required this.stats});

  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final entries = stats.minutesByCourse().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final most = entries.isEmpty ? 1 : entries.first.value;
    return Card(
      child: Column(
        children: [
          for (final MapEntry(key: id, value: minutes) in entries)
            if (context.course(id) case final course?)
              InkWell(
                onTap: () => context.push<void>(CoursePage(courseId: id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      CourseCover(course: course, width: 30, height: 38),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [
                            Text(course.title, style: context.text.titleSmall),
                            LinearProgressIndicator(
                              value: minutes / most,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(6),
                              color: Color(course.color),
                              backgroundColor: context.colors.outlineVariant,
                            ),
                          ],
                        ),
                      ),
                      Text('$minutes min', style: context.text.labelLarge),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
