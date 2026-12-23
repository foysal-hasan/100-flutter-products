import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/document.dart';
import '../../domain/interview.dart';
import '../../domain/job.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/application_history.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/interview_card.dart';
import '../widgets/job_card.dart';
import '../widgets/offer_card.dart';
import '../widgets/status_track.dart';
import 'chat_page.dart';
import 'interview_form_page.dart';
import 'job_page.dart';
import '../widgets/tone_pill.dart';

class ApplicationPage extends StatelessWidget {
  const ApplicationPage({super.key, required this.applicationId});

  final String applicationId;

  @override
  Widget build(BuildContext context) {
    final application = context.watch<CollectionCubit<Application>>().byId(
      applicationId,
    );
    if (application == null) return Scaffold(appBar: AppBar());
    final job = context.job(application.jobId);
    final interviews =
        context
            .watch<CollectionCubit<Interview>>()
            .items
            .where((i) => i.applicationId == applicationId)
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final chat = CareerDesk.of(context).conversationFor(application.jobId);
    final document = context.watch<CollectionCubit<Document>>().byId(
      application.documentId ?? '',
    );
    final silent = application.silentDays(
      DateTime.now(),
      limit: context.watch<PreferencesCubit>().state.followUpDays,
    );
    final active = application.status.isActive;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Application'),
        actions: [
          if (chat != null)
            IconButton(
              tooltip: 'Message ${chat.person}',
              onPressed: () =>
                  context.push<void>(ChatPage(conversationId: chat.id)),
              icon: const Icon(Icons.chat_bubble_outline_rounded),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          if (job != null) _JobHeader(job),
          const SizedBox(height: 16),
          if (active)
            StatusTrack(application.status)
          else
            Align(
              alignment: Alignment.centerLeft,
              child: TonePill(
                application.status.label,
                color: application.status.color,
              ),
            ),
          if (silent != null) ...[
            const SizedBox(height: 16),
            _FollowUp(application: application, days: silent),
          ],
          if (application.offer != null) ...[
            const SectionHeader('Offer'),
            OfferCard(application: application),
          ],
          SectionHeader(
            'Interviews',
            actionLabel: active ? 'Add' : null,
            onAction: () => context.push<void>(
              InterviewFormPage(applicationId: applicationId),
            ),
          ),
          if (interviews.isEmpty)
            const AppCard(child: Text('Nothing planned yet.')),
          for (final i in interviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InterviewCard(i),
            ),
          const SectionHeader('History and notes'),
          ApplicationHistory(application),
          const SectionHeader('What you sent'),
          RowGroup(
            children: [
              DetailRow('CV', document?.name ?? 'Deleted since'),
              for (final MapEntry(:key, :value) in application.answers.entries)
                InfoTile(title: key, subtitle: value, titleLines: 2),
              if (application.letter.isNotEmpty)
                InfoTile(title: 'Cover letter', subtitle: application.letter),
            ],
          ),
        ],
      ),
      bottomNavigationBar: active ? _Actions(application) : null,
    );
  }
}

class _JobHeader extends StatelessWidget {
  const _JobHeader(this.job);

  final Job job;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: InfoTile(
      leading: CompanyMark(job.company),
      title: job.title,
      subtitle: '${job.company} · ${job.place}',
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push<void>(JobPage(jobId: job.id)),
    ),
  );
}

class _FollowUp extends StatelessWidget {
  const _FollowUp({required this.application, required this.days});

  final Application application;
  final int days;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Callout(
        'No news for $days days. A short, friendly message is fine now.',
        icon: Icons.notifications_active_outlined,
        color: const Color(0xFFD97706),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => CareerDesk.of(
            context,
          ).restore(application.addEvent('You followed up', DateTime.now())),
          child: const Text('I followed up'),
        ),
      ),
    ],
  );
}

class _Actions extends StatelessWidget {
  const _Actions(this.application);

  final Application application;

  void _move(BuildContext context, ApplicationStatus status) {
    final desk = CareerDesk.of(context);
    final before = application;
    desk.move(application, status);
    context.undoToast(
      'Marked as ${status.label.toLowerCase()}',
      () => desk.restore(before),
    );
  }

  Future<void> _more(BuildContext context) => context.sheet<void>(
    (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Update status', style: sheet.text.titleLarge),
        const SizedBox(height: 8),
        for (final (status, text) in [
          for (final s in ApplicationStatus.track)
            if (s != application.status && s != ApplicationStatus.offer)
              (s, s.label),
          (ApplicationStatus.rejected, 'They said no'),
          (ApplicationStatus.withdrawn, 'Withdraw my application'),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(radius: 6, backgroundColor: status.color),
            title: Text(text),
            onTap: () {
              sheet.pop<void>();
              _move(context, status);
            },
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final next = application.status.next;
    final needsOffer =
        next == ApplicationStatus.offer ||
        application.status == ApplicationStatus.offer &&
            application.offer == null;
    return BottomBar(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _more(context),
              child: const Text('Update status'),
            ),
          ),
          if (needsOffer)
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    context.sheet<void>((_) => OfferForm(application)),
                child: const Text('Add offer'),
              ),
            )
          else if (next != null)
            Expanded(
              child: FilledButton(
                onPressed: () => _move(context, next),
                child: Text(next.label, maxLines: 1),
              ),
            )
          else
            Expanded(
              child: FilledButton(
                onPressed: application.offer!.isExpired(DateTime.now())
                    ? null
                    : () => _accept(context),
                child: const Text('Accept offer'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _accept(BuildContext context) async {
    final desk = CareerDesk.of(context);
    final confirmed = await context.confirm(
      title: 'Accept this offer?',
      message: 'Remember to withdraw your other applications.',
      action: 'Accept',
    );
    if (!confirmed || !context.mounted) return;
    desk.move(application, ApplicationStatus.accepted);
    context.toast('Congratulations on the new job!');
  }
}
