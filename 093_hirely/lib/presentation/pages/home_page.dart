import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/interview.dart';
import '../../domain/job.dart';
import '../../domain/job_filter.dart';
import '../../domain/profile.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/interview_card.dart';
import '../widgets/job_card.dart';
import 'inbox_page.dart';
import 'offers_page.dart';
import 'saved_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final applications = context.watch<CollectionCubit<Application>>().items;
    final applied = {for (final a in applications) a.jobId};
    final next =
        context
            .watch<CollectionCubit<Interview>>()
            .items
            .where((i) => !i.isPast(now))
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final offers = applications.where(
      (a) => a.status == ApplicationStatus.offer && a.offer != null,
    );
    final strength = profileStrength(context.profile);
    return Scaffold(
      body: CollectionView<Job>(
        builder: (context, jobs) {
          final recommended = const JobFilter()
              .apply(jobs, context.profile, now)
              .where((j) => !applied.contains(j.id))
              .take(5);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const _Header(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (next.isNotEmpty) ...[
                      const SectionHeader('Next interview'),
                      InterviewCard(next.first),
                    ],
                    if (offers.length > 1) ...[
                      const SizedBox(height: 14),
                      AppCard(
                        onTap: () => context.push<void>(const OffersPage()),
                        child: Row(
                          spacing: 14,
                          children: [
                            const IconTile(
                              Icons.balance_rounded,
                              color: Color(0xFF059669),
                              size: 46,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'You have ${offers.length} offers',
                                    style: context.text.titleMedium,
                                  ),
                                  const Muted('Compare pay, holidays and days'),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ],
                    if (strength < 100) ...[
                      const SizedBox(height: 14),
                      AppCard(
                        onTap: () => AppShell.goTo(context, 4),
                        child: ShareRow(
                          label: 'Profile strength',
                          value: '$strength%',
                          share: strength / 100,
                        ),
                      ),
                    ],
                    SectionHeader(
                      'For you',
                      actionLabel: 'See all',
                      onAction: () => AppShell.goTo(context, 1),
                    ),
                    for (final job in recommended)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: JobCard(job),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final applications = context.watch<CollectionCubit<Application>>().items;
    final interviews = applications
        .where((a) => a.status == ApplicationStatus.interview)
        .length;
    final saved = context.watch<CollectionCubit<SavedJob>>().items.length;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1D4ED8),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hi ${name.split(' ').first}, find work you like',
                      maxLines: 2,
                      style: context.text.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const InboxButton(color: Colors.white),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  spacing: 10,
                  children: [
                    _Count(
                      '${applications.where((a) => a.status.isActive).length}',
                      'Active',
                      () => AppShell.goTo(context, 2),
                    ),
                    _Count(
                      '$interviews',
                      'Interviewing',
                      () => AppShell.goTo(context, 2),
                    ),
                    _Count(
                      '$saved',
                      'Saved',
                      () => context.push<void>(const SavedPage()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label, this.onTap);

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: context.text.titleLarge?.copyWith(
                  color: const Color(0xFFFCD34D),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
