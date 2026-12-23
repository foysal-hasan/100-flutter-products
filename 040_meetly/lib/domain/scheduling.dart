import 'meeting.dart';

/// Open meetings that share attendees with [draft] at the same time, with the
/// people who would be double-booked.
Map<Meeting, List<String>> clashes(Meeting draft, Iterable<Meeting> meetings) =>
    {
      for (final m in meetings)
        if (m.id != draft.id &&
            !m.isClosed &&
            draft.start.isBefore(m.end) &&
            m.start.isBefore(draft.end))
          if (draft.attendees.where(m.attendees.contains).toList()
              case final people when people.isNotEmpty)
            m: people,
    };

enum Cadence {
  week('Next week', 7),
  fortnight('In two weeks', 14),
  month('In four weeks', 28);

  const Cadence(this.label, this.days);

  final String label;
  final int days;

  /// Same time of day after [days], moved to Monday when it falls on a
  /// weekend.
  DateTime from(DateTime start) {
    var date = DateTime(
      start.year,
      start.month,
      start.day + days,
      start.hour,
      start.minute,
    );
    while (date.weekday > DateTime.friday) {
      date = DateTime(
        date.year,
        date.month,
        date.day + 1,
        date.hour,
        date.minute,
      );
    }
    return date;
  }
}

/// Follow-up to [previous]: same people, unfinished and parked topics, and a
/// review topic when actions are still open.
Meeting planNext(
  Meeting previous, {
  required DateTime start,
  required String Function() newId,
}) {
  final open = previous.actions.where((a) => !a.done).length;
  return Meeting(
    id: newId(),
    title: previous.title,
    start: start,
    minutes: previous.minutes,
    attendees: previous.attendees,
    place: previous.place,
    purpose: previous.purpose,
    seriesId: previous.series,
    agenda: [
      if (open > 0)
        AgendaItem(
          id: newId(),
          text: open == 1
              ? 'Review 1 open action'
              : 'Review $open open actions',
          minutes: 5,
        ),
      for (final topic in previous.agenda)
        if (!topic.done)
          AgendaItem(
            id: newId(),
            text: topic.text,
            minutes: topic.minutes,
            ownerId: topic.ownerId,
          ),
      for (final text in previous.parked) AgendaItem(id: newId(), text: text),
    ],
  );
}

/// Meetings in the same chain of follow-ups, oldest first.
List<Meeting> seriesOf(Meeting meeting, Iterable<Meeting> meetings) =>
    meetings.where((m) => m.series == meeting.series).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
