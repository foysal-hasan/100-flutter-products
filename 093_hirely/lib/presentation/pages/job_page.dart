import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/job.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/form_fields.dart';
import '../widgets/job_card.dart';
import '../widgets/job_insights.dart';
import 'application_page.dart';
import 'apply_page.dart';
import 'company_page.dart';
import '../widgets/tone_pill.dart';

class JobPage extends StatelessWidget {
  const JobPage({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) {
    final job = context.job(jobId);
    if (job == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.work_off_outlined,
          title: 'This job is no longer listed',
        ),
      );
    }
    final now = DateTime.now();
    final jobs = context.watch<CollectionCubit<Job>>().items;
    final applications = context.watch<CollectionCubit<Application>>().items;
    final application = applications
        .where((a) => a.jobId == jobId && a.status.isActive)
        .firstOrNull;
    final blocker = applyBlocker(job, applications, now);
    final insight = salaryInsight(job, jobs);
    final similar = similarJobs(job, jobs, now).take(3).toList();
    final preferences = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(actions: [SaveButton(job), const SizedBox(width: 8)]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              CompanyMark(job.company, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.title, style: context.text.headlineSmall),
                    InkWell(
                      onTap: () => context.push<void>(
                        CompanyPage(companyId: job.companyId),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          job.company,
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            preferences.salary(job.salaryMin, job.salaryMax),
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TonePill(
                job.remote ? 'Remote, based in ${job.location}' : job.location,
                icon: Icons.place_outlined,
              ),
              TonePill(job.type.label, icon: Icons.schedule_rounded),
              TonePill(job.level.label, icon: Icons.stairs_outlined),
              TonePill(
                job.isClosed(now)
                    ? 'Closed ${Fmt.dayMonth(job.closes)}'
                    : 'Apply by ${Fmt.dayMonth(job.closes)}',
                icon: Icons.event_outlined,
                color: job.daysLeft(now) <= 3 ? context.colors.error : null,
              ),
            ],
          ),
          if (preferences.showMatch) ...[
            const SizedBox(height: 18),
            MatchCard(job),
          ],
          const SectionHeader('The role'),
          Text(job.about, style: context.text.bodyLarge),
          const SectionHeader('What you bring'),
          _Bullets(job.requirements, Icons.check_rounded),
          const SectionHeader('What you get'),
          _Bullets(job.benefits, Icons.favorite_border_rounded),
          if (insight != null) ...[
            const SectionHeader('Salary check'),
            SalaryCard(job: job, insight: insight),
          ],
          if (similar.isNotEmpty) ...[
            const SectionHeader('Similar roles'),
            for (final other in similar)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: JobCard(other),
              ),
          ],
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: application != null
              ? () => context.push<void>(
                  ApplicationPage(applicationId: application.id),
                )
              : blocker == null
              ? () => context.push<void>(ApplyPage(job: job))
              : null,
          child: Text(
            application != null
                ? 'View your application'
                : blocker ?? 'Apply now',
          ),
        ),
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets(this.items, this.icon);

  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 10,
    children: [
      for (final item in items)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Icon(icon, size: 20, color: context.colors.primary),
            Expanded(child: Text(item, style: context.text.bodyMedium)),
          ],
        ),
    ],
  );
}
