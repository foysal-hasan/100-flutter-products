import 'package:bookclub/core/core.dart';

import '../../domain/meeting.dart';
import '../room_scope.dart';
import '../widgets/meeting_tile.dart';
import 'edit_meeting_page.dart';

enum _View {
  upcoming('Upcoming'),
  going('Going'),
  past('Past');

  const _View(this.label);

  final String label;
}

class MeetingsPage extends StatefulWidget {
  const MeetingsPage({super.key});

  @override
  State<MeetingsPage> createState() => _MeetingsPageState();
}

class _MeetingsPageState extends State<MeetingsPage> {
  _View _view = _View.upcoming;

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    return Scaffold(
      appBar: AppBar(title: const Text('Meetings')),
      floatingActionButton: room.myClubs.isEmpty
          ? null
          : FloatingActionButton.extended(
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              heroTag: 'schedule',
              onPressed: () => context.push<void>(const EditMeetingPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Schedule'),
            ),
      body: CollectionView<Meeting>(
        builder: (context, _) {
          final now = DateTime.now();
          final meetings = switch (_view) {
            _View.upcoming => upcoming(room.myMeetings, now),
            _View.going => upcoming(
              room.myMeetings.where((m) => m.going && !m.cancelled),
              now,
            ),
            _View.past => past(room.myMeetings, now),
          };
          String? month;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              SegmentedButton<_View>(
                showSelectedIcon: false,
                segments: [
                  for (final v in _View.values)
                    ButtonSegment(value: v, label: Text(v.label)),
                ],
                selected: {_view},
                onSelectionChanged: (s) => setState(() => _view = s.first),
              ),
              if (meetings.isEmpty)
                EmptyState(
                  icon: Icons.event_rounded,
                  title: _view == _View.past
                      ? 'No past meetings'
                      : 'No meetings planned',
                  message: 'Meetings from your clubs appear here.',
                ),
              for (final m in meetings) ...[
                if (month != (month = Fmt.pattern('MMMM y', m.startsAt)))
                  SectionHeader(month),
                MeetingTile(
                  key: ValueKey(m.id),
                  meeting: m,
                  clubName: room.club(m.clubId)?.name,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
