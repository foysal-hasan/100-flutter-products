import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/interview.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/job_card.dart';
import '../widgets/status_track.dart';
import 'application_page.dart';
import 'interviews_page.dart';
import 'offers_page.dart';
import '../widgets/tone_pill.dart';

class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  var _archived = false;
  ApplicationStatus? _status;

  @override
  Widget build(BuildContext context) {
    final upcoming = context
        .watch<CollectionCubit<Interview>>()
        .items
        .where((i) => !i.isPast(DateTime.now()))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Applications'),
        actions: [
          IconButton(
            tooltip: 'Interviews',
            onPressed: () => context.push<void>(const InterviewsPage()),
            icon: Badge.count(
              count: upcoming,
              isLabelVisible: upcoming > 0,
              child: const Icon(Icons.event_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Compare offers',
            onPressed: () => context.push<void>(const OffersPage()),
            icon: const Icon(Icons.balance_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CollectionView<Application>(
        empty: const EmptyState(
          icon: Icons.assignment_outlined,
          title: 'No applications yet',
          message: 'Jobs you apply for are tracked here.',
        ),
        builder: (context, all) {
          final active = all.where((a) => a.status.isActive).toList();
          final shown =
              (_archived
                      ? all.where((a) => !a.status.isActive)
                      : active.where(
                          (a) => _status == null || a.status == _status,
                        ))
                  .toList()
                ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text('Active ${active.length}'),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Archive ${all.length - active.length}'),
                  ),
                ],
                selected: {_archived},
                onSelectionChanged: (s) => setState(() => _archived = s.first),
              ),
              if (!_archived) ...[
                const SizedBox(height: 14),
                ChoiceChips<ApplicationStatus?>(
                  values: const [null, ...ApplicationStatus.track],
                  selected: _status,
                  labelOf: (s) => s == null
                      ? 'All'
                      : '${s.label} ${active.where((a) => a.status == s).length}',
                  onSelected: (s) => setState(() => _status = s),
                ),
              ],
              const SizedBox(height: 14),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Nothing here',
                  actionLabel: _status == null ? null : 'Show all',
                  onAction: () => setState(() => _status = null),
                ),
              for (final a in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ApplicationCard(a),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard(this.application);

  final Application application;

  @override
  Widget build(BuildContext context) {
    final job = context.job(application.jobId);
    final status = application.status;
    final silent = application.silentDays(
      DateTime.now(),
      limit: context.watch<PreferencesCubit>().state.followUpDays,
    );
    return AppCard(
      onTap: () =>
          context.push<void>(ApplicationPage(applicationId: application.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 12,
            children: [
              CompanyMark(job?.company ?? '?', size: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job?.title ?? 'Removed job',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Muted(
                      '${job?.company ?? ''} · ${Fmt.dayMonth(application.date)}',
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              if (!status.isActive) TonePill(status.label, color: status.color),
            ],
          ),
          if (status.isActive) ...[
            const SizedBox(height: 14),
            StatusTrack(status),
          ],
          if (silent != null) ...[
            const SizedBox(height: 12),
            TonePill(
              'No news for $silent days',
              icon: Icons.notifications_active_outlined,
              color: const Color(0xFFD97706),
            ),
          ],
        ],
      ),
    );
  }
}
