import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../../domain/scheduling.dart';
import '../cubits/live_cubit.dart';
import '../meeting_context.dart';
import '../widgets/people_widgets.dart';
import 'inbox_page.dart';
import 'live_page.dart';
import 'meeting_editor_page.dart';
import 'meeting_page.dart';
import 'meetly_settings_page.dart';
import 'search_page.dart';

class MeetingsPage extends StatefulWidget {
  const MeetingsPage({super.key});

  @override
  State<MeetingsPage> createState() => _MeetingsPageState();
}

class _MeetingsPageState extends State<MeetingsPage> {
  bool _upcoming = true;

  @override
  Widget build(BuildContext context) {
    final notices = watchInbox(context).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meetly'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: notices,
              isLabelVisible: notices > 0,
              child: const Icon(Icons.inbox_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const MeetlySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_meeting',
        onPressed: () => context.push<void>(const MeetingEditorPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Meeting'),
      ),
      body: CollectionView<Meeting>(
        builder: (context, items) {
          final today = DateTime.now().dateOnly;
          final shown =
              items
                  .where(
                    (m) => (m.isClosed || m.start.isBefore(today)) != _upcoming,
                  )
                  .toList()
                ..sort(
                  (a, b) => _upcoming
                      ? a.start.compareTo(b.start)
                      : b.start.compareTo(a.start),
                );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              const _LiveBanner(),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('Upcoming')),
                  ButtonSegment(value: false, label: Text('Past')),
                ],
                selected: {_upcoming},
                onSelectionChanged: (s) => setState(() => _upcoming = s.first),
              ),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.event_available_rounded,
                  title: _upcoming ? 'Nothing scheduled' : 'No past meetings',
                  message: _upcoming
                      ? 'Enjoy the quiet, or plan the next one.'
                      : null,
                ),
              for (final (i, m) in shown.indexed) ...[
                if (i == 0 || !m.start.isSameDay(shown[i - 1].start))
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 10),
                    child: Text(
                      dayLabel(m.start),
                      style: context.text.titleMedium,
                    ),
                  )
                else
                  const SizedBox(height: 10),
                _MeetingCard(
                  meeting: m,
                  hasClash: _upcoming && clashes(m, items).isNotEmpty,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Returns to the running meeting.
class _LiveBanner extends StatelessWidget {
  const _LiveBanner();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<LiveCubit>().state;
    final meeting = context.watchMeeting(session?.meetingId ?? '');
    if (meeting == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        color: context.colors.primary,
        onTap: () => context.push<void>(LivePage(meetingId: meeting.id)),
        child: Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: context.colors.onPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${meeting.title} is running',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.onPrimary,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.colors.onPrimary),
          ],
        ),
      ),
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({required this.meeting, required this.hasClash});

  final Meeting meeting;
  final bool hasClash;

  @override
  Widget build(BuildContext context) {
    final needsClosing = meeting.needsClosing(DateTime.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final summary = meeting.isClosed
        ? [
            countLabel(meeting.decisions.length, 'decision'),
            countLabel(meeting.actions.length, 'action'),
          ].join(', ')
        : meeting.agenda.isEmpty
        ? 'No agenda yet'
        : '${countLabel(meeting.agenda.length, 'topic')}, '
              '${meeting.plannedMinutes} of ${meeting.minutes} min';
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(MeetingPage(meetingId: meeting.id)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 72,
              padding: const EdgeInsets.symmetric(vertical: 16),
              color: context.colors.primary.withValues(
                alpha: meeting.isClosed ? 0.05 : 0.10,
              ),
              child: Column(
                children: [
                  Text(
                    Fmt.time(meeting.start),
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    minutesLabel(meeting.actualMinutes),
                    textAlign: TextAlign.center,
                    style: muted,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meeting.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary,
                      style: meeting.agenda.isEmpty && !meeting.isClosed
                          ? muted?.copyWith(color: context.alert)
                          : muted,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        AvatarStack(ids: meeting.attendees),
                        const Spacer(),
                        if (needsClosing)
                          Pill('Wrap up', color: context.alert)
                        else if (hasClash)
                          Pill(
                            'Clash',
                            icon: Icons.warning_amber_rounded,
                            color: context.alert,
                          )
                        else if (meeting.rating > 0)
                          RatingStars(meeting.rating.toDouble(), size: 14),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
