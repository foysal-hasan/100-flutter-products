import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import '../widgets/decision_tile.dart';
import 'meeting_page.dart';

/// Searches meetings, topics, notes, decisions and actions at once.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';

  bool _has(String text) => text.toLowerCase().contains(_query);

  @override
  Widget build(BuildContext context) {
    final meetings = [...context.watchMeetings()]
      ..sort((a, b) => b.start.compareTo(a.start));
    final byTitle = [
      for (final m in meetings)
        if (_has('${m.title} ${m.purpose} ${m.place} ${m.notes}') ||
            m.attendees.any((id) => _has(context.personName(id))))
          m,
    ];
    final topics = [
      for (final m in meetings)
        for (final a in m.agenda)
          if (_has('${a.text} ${a.notes}')) (m, a),
    ];
    final decisions = [
      for (final m in meetings)
        for (final d in m.decisions)
          if (_has('${d.text} ${d.reason}')) (m, d),
    ];
    final actions = [
      for (final m in meetings)
        for (final a in m.actions)
          if (_has(a.text)) (m, a),
    ];
    final nothing =
        byTitle.isEmpty &&
        topics.isEmpty &&
        decisions.isEmpty &&
        actions.isEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SearchField(
            hint: 'Meetings, topics, people, decisions',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          if (_query.isEmpty)
            const EmptyState(
              icon: Icons.manage_search_rounded,
              title: 'What was it again?',
              message: 'Type a word from the meeting, a name or a decision.',
            )
          else if (nothing)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Nothing found',
              message: 'Try a shorter word.',
            )
          else ...[
            if (decisions.isNotEmpty) ...[
              SectionHeader('Decisions (${decisions.length})'),
              ListCard(
                children: [
                  for (final (m, d) in decisions)
                    DecisionTile(meeting: m, decision: d, showMeeting: true),
                ],
              ),
            ],
            if (actions.isNotEmpty) ...[
              SectionHeader('Actions (${actions.length})'),
              ListCard(
                children: [
                  for (final (m, a) in actions)
                    ActionTile(meeting: m, action: a, showMeeting: true),
                ],
              ),
            ],
            if (topics.isNotEmpty) ...[
              SectionHeader('Topics (${topics.length})'),
              ListCard(
                children: [
                  for (final (m, a) in topics)
                    _Hit(meeting: m, title: a.text, body: a.notes),
                ],
              ),
            ],
            if (byTitle.isNotEmpty) ...[
              SectionHeader('Meetings (${byTitle.length})'),
              ListCard(
                children: [
                  for (final m in byTitle)
                    _Hit(meeting: m, title: m.title, body: m.purpose),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Hit extends StatelessWidget {
  const _Hit({required this.meeting, required this.title, required this.body});

  final Meeting meeting;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(
      [
        if (body.isNotEmpty) body,
        if (title == meeting.title)
          Fmt.date(meeting.start)
        else
          '${meeting.title}, ${Fmt.date(meeting.start)}',
      ].join('\n'),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    ),
    onTap: () => context.push<void>(MeetingPage(meetingId: meeting.id)),
  );
}
