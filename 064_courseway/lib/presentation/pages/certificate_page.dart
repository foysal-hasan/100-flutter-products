import 'package:courseway/core/core.dart';
import 'package:flutter/services.dart';

import '../learn_context.dart';
import '../widgets/certificate_view.dart';
import 'course_page.dart';

class CertificatePage extends StatelessWidget {
  const CertificatePage({super.key, required this.courseId});

  final String courseId;

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) context.toast('Copied');
  }

  @override
  Widget build(BuildContext context) {
    final course = context.course(courseId);
    final enrolment = context.watchEnrolment(courseId);
    final code = enrolment?.certificateCode;
    if (course == null || enrolment == null || code == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.workspace_premium_outlined,
          title: 'No certificate yet',
          message: 'Pass the final quiz to earn it.',
        ),
      );
    }
    final issued = Fmt.date(enrolment.certifiedAt!);
    final name = context.userName;
    return Scaffold(
      appBar: AppBar(title: const Text('Certificate')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          CertificateView(
            name: name,
            course: course,
            teacher: context.teacherOf(course)?.name ?? '',
            issued: issued,
            code: code,
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Certificate number'),
                  subtitle: Text(code),
                  trailing: IconButton(
                    tooltip: 'Copy number',
                    onPressed: () => _copy(context, code),
                    icon: const Icon(Icons.copy_rounded),
                  ),
                ),
                ListTile(
                  title: const Text('Final quiz'),
                  trailing: Text(
                    Fmt.percent(enrolment.bestScore ?? 0),
                    style: context.text.titleMedium,
                  ),
                ),
                ListTile(
                  title: const Text('Project'),
                  subtitle: Text(course.project.title),
                  trailing: const Icon(Icons.check_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _copy(
              context,
              '$name completed "${course.title}" on Courseway on $issued. '
              'Certificate $code.',
            ),
            icon: const Icon(Icons.ios_share_rounded, size: 20),
            label: const Text('Copy text for your CV'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => context.push<void>(CoursePage(courseId: courseId)),
            child: const Text('Open the course'),
          ),
        ],
      ),
    );
  }
}
