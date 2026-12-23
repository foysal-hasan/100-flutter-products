import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/interview.dart';
import '../cubits/career_desk.dart';
import '../pages/interview_page.dart';
import 'blocks.dart';

class InterviewCard extends StatelessWidget {
  const InterviewCard(this.interview, {super.key});

  final Interview interview;

  @override
  Widget build(BuildContext context) {
    final application = context.watch<CollectionCubit<Application>>().byId(
      interview.applicationId,
    );
    final job = application == null ? null : context.job(application.jobId);
    final past = interview.isPast(DateTime.now());
    return AppCard(
      onTap: () => context.push<void>(InterviewPage(interviewId: interview.id)),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: past
                  ? context.colors.outlineVariant
                  : const Color(0xFFFCD34D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  Fmt.pattern('MMM', interview.start),
                  style: context.text.labelMedium?.copyWith(
                    color: past ? null : const Color(0xFF422006),
                  ),
                ),
                Text(
                  '${interview.start.day}',
                  style: context.text.titleLarge?.copyWith(
                    color: past ? null : const Color(0xFF422006),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job == null
                      ? 'Interview'
                      : '${job.company}, ${interview.kind.label.toLowerCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Muted(
                  '${Fmt.pattern('EEEE', interview.start)}, ${Fmt.time(interview.start)} to ${Fmt.time(interview.end)}',
                  maxLines: 1,
                ),
                if (!past) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: interview.done.length / prepTasks.length,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    backgroundColor: context.colors.outlineVariant,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${interview.done.length} of ${prepTasks.length} prepared',
                    style: context.text.labelSmall,
                  ),
                ],
              ],
            ),
          ),
          Icon(interview.kind.icon, color: context.colors.primary),
        ],
      ),
    );
  }
}
