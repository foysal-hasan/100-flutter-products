import 'package:flutter/services.dart';
import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/interview.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/job_card.dart';
import 'application_page.dart';
import 'interview_form_page.dart';
import '../widgets/tone_pill.dart';

class InterviewPage extends StatelessWidget {
  const InterviewPage({super.key, required this.interviewId});

  final String interviewId;

  @override
  Widget build(BuildContext context) {
    final interviews = context.watch<CollectionCubit<Interview>>();
    final interview = interviews.byId(interviewId);
    if (interview == null) return Scaffold(appBar: AppBar());
    final application = context.watch<CollectionCubit<Application>>().byId(
      interview.applicationId,
    );
    final job = application == null ? null : context.job(application.jobId);
    final past = interview.isPast(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text('${interview.kind.label} interview'),
        actions: [
          IconButton(
            tooltip: 'Edit interview',
            onPressed: () => context.push<void>(
              InterviewFormPage(
                applicationId: interview.applicationId,
                interview: interview,
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete interview',
            onPressed: () {
              interviews.remove(interview.id);
              context
                ..undoToast(
                  'Interview deleted',
                  () => interviews.add(interview),
                )
                ..pop<void>();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: past
                  ? context.colors.surfaceContainerHighest
                  : const Color(0xFFFCD34D),
              borderRadius: BorderRadius.circular(22),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: past ? null : const Color(0xFF422006)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Fmt.pattern('EEEE, d MMMM', interview.start),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${Fmt.time(interview.start)} – ${Fmt.time(interview.end)}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    past
                        ? 'This interview is over'
                        : 'Starts in ${_until(interview.start)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          RowGroup(
            children: [
              InfoTile(
                leading: IconTile(interview.kind.icon),
                title: interview.place,
                titleLines: 2,
                trailing: const Icon(Icons.copy_rounded, size: 18),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: interview.place));
                  context.toast('Copied');
                },
              ),
              if (application != null && job != null)
                InfoTile(
                  leading: CompanyMark(job.company, size: 38),
                  title: job.title,
                  subtitle: job.company,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(
                    ApplicationPage(applicationId: application.id),
                  ),
                ),
            ],
          ),
          SectionHeader(
            'Prepare (${interview.done.length} of ${prepTasks.length})',
          ),
          RowGroup(
            children: [
              for (final (i, task) in prepTasks.indexed)
                CheckboxListTile(
                  value: interview.done.contains(i),
                  onChanged: (_) => interviews.update(interview.toggle(i)),
                  title: Text(task, style: context.text.bodyMedium),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ],
          ),
          if (job != null) ...[
            const SectionHeader('They will probably ask about'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final s in job.skills) TonePill(s)],
            ),
          ],
        ],
      ),
    );
  }

  static String _until(DateTime start) {
    final left = start.difference(DateTime.now());
    if (left.inDays >= 1) return plural(left.inDays, 'day');
    if (left.inHours >= 1) return plural(left.inHours, 'hour');
    return plural(left.inMinutes.clamp(0, 59), 'minute');
  }
}
