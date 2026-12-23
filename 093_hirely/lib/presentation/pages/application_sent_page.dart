import 'package:hirely/core/core.dart';

import '../../domain/job.dart';
import '../widgets/blocks.dart';
import 'application_page.dart';

/// Confirmation after applying.
class ApplicationSentPage extends StatelessWidget {
  const ApplicationSentPage({
    super.key,
    required this.job,
    required this.applicationId,
  });

  final Job job;
  final String applicationId;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const Icon(
              Icons.mark_email_read_rounded,
              size: 96,
              color: Color(0xFF059669),
            ),
            const SizedBox(height: 24),
            Text(
              'Application sent',
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: 8),
            Muted(
              '${job.title} at ${job.company}. We remind you to follow up if there is no news.',
              center: true,
            ),
            const Spacer(),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pushReplacement<void, void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          ApplicationPage(applicationId: applicationId),
                    ),
                  ),
              child: const Text('Track this application'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Back to jobs'),
            ),
          ],
        ),
      ),
    ),
  );
}
