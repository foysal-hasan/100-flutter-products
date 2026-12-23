import 'package:meetly/core/core.dart' show Fmt;

import 'meeting.dart';

/// Meeting minutes as plain text for email or chat. Empty sections are left
/// out. [nameOf] resolves person ids.
String writeMinutes(Meeting meeting, String Function(String id) nameOf) {
  String owner(String id) => id.isEmpty ? '' : ' (${nameOf(id)})';
  final topics = meeting.agenda.where((a) => a.done || a.notes.isNotEmpty);
  final open = meeting.agenda.where((a) => !a.done);
  final sections = [
    [
      meeting.title,
      '${Fmt.date(meeting.start)}, ${Fmt.time(meeting.start)}, '
          '${meeting.actualMinutes} min'
          '${meeting.place.isEmpty ? '' : ', ${meeting.place}'}',
      'Present: ${meeting.attendees.map(nameOf).join(', ')}',
    ],
    if (meeting.decisions.isNotEmpty)
      [
        'DECISIONS',
        for (final d in meeting.decisions)
          '- ${d.text}${d.reason.isEmpty ? '' : '\n  Why: ${d.reason}'}',
      ],
    if (meeting.actions.isNotEmpty)
      [
        'ACTIONS',
        for (final a in meeting.actions)
          '- [${a.done ? 'x' : ' '}] ${a.text}: ${nameOf(a.ownerId)}, '
              'due ${Fmt.date(a.due)}',
      ],
    if (topics.isNotEmpty)
      [
        'DISCUSSED',
        for (final t in topics)
          '- ${t.text}${owner(t.ownerId)}'
              '${t.notes.isEmpty ? '' : '\n  ${t.notes}'}',
      ],
    if (open.isNotEmpty || meeting.parked.isNotEmpty)
      [
        'NOT COVERED',
        for (final t in open) '- ${t.text}',
        for (final p in meeting.parked) '- $p (parked)',
      ],
    if (meeting.notes.isNotEmpty) ['NOTES', meeting.notes],
  ];
  return sections.map((s) => s.join('\n')).join('\n\n');
}
