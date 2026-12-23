import 'package:meetly/core/core.dart' show Entity;

import 'meeting.dart';

/// Reusable meeting outline.
class AgendaTemplate extends Entity {
  const AgendaTemplate({
    required this.id,
    required this.name,
    required this.topics,
    this.purpose = '',
  });

  factory AgendaTemplate.fromMeeting(Meeting meeting, String id) =>
      AgendaTemplate(
        id: id,
        name: meeting.title,
        purpose: meeting.purpose,
        topics: [for (final a in meeting.agenda) (a.text, a.minutes)],
      );

  @override
  final String id;
  final String name;
  final String purpose;

  /// Topic and planned minutes.
  final List<(String, int)> topics;

  int get minutes => topics.fold(0, (sum, t) => sum + t.$2);

  List<AgendaItem> agenda(String Function() newId) => [
    for (final (text, minutes) in topics)
      AgendaItem(id: newId(), text: text, minutes: minutes),
  ];

  @override
  List<Object?> get props => [id, name, purpose, topics];
}
