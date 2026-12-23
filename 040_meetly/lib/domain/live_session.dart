import 'package:meetly/core/core.dart' show Equatable;

import 'meeting.dart';

/// Which topic of which meeting is being discussed, and since when.
class LiveSession extends Equatable {
  const LiveSession({
    required this.meetingId,
    required this.topicId,
    required this.since,
  });

  final String meetingId;

  /// Empty when every topic is finished.
  final String topicId;
  final DateTime since;

  @override
  List<Object?> get props => [meetingId, topicId, since];
}

/// Seconds spent on [topic] including the running stretch.
int topicSeconds(AgendaItem topic, LiveSession? session, DateTime now) {
  if (session == null || session.topicId != topic.id) return topic.secondsSpent;
  final running = now.difference(session.since).inSeconds;
  return topic.secondsSpent + (running < 0 ? 0 : running);
}

/// Starts [meeting] on its first unfinished topic.
(Meeting, LiveSession) beginMeeting(Meeting meeting, DateTime now) => (
  meeting.copyWith(startedAt: () => meeting.startedAt ?? now),
  LiveSession(meetingId: meeting.id, topicId: _nextTopic(meeting), since: now),
);

String _nextTopic(Meeting meeting) =>
    meeting.agenda.where((a) => !a.done).firstOrNull?.id ?? '';

/// Books the time of the current topic and moves to [topicId], or to the next
/// unfinished topic. [finish] checks the current topic off.
(Meeting, LiveSession) moveOn(
  Meeting meeting,
  LiveSession session,
  DateTime now, {
  bool finish = true,
  String? topicId,
}) {
  final next = _book(meeting, session, now, finish: finish);
  return (
    next,
    LiveSession(
      meetingId: meeting.id,
      topicId: topicId ?? _nextTopic(next),
      since: now,
    ),
  );
}

Meeting _book(
  Meeting meeting,
  LiveSession session,
  DateTime now, {
  required bool finish,
}) => meeting.copyWith(
  agenda: [
    for (final topic in meeting.agenda)
      topic.id == session.topicId
          ? topic.copyWith(
              secondsSpent: topicSeconds(topic, session, now),
              done: finish || topic.done,
            )
          : topic,
  ],
);

/// Closes the meeting. The topic under discussion keeps its state.
Meeting endMeeting(Meeting meeting, LiveSession? session, DateTime now) {
  final booked = session == null
      ? meeting
      : _book(meeting, session, now, finish: false);
  return booked.copyWith(
    startedAt: () => meeting.startedAt ?? meeting.start,
    endedAt: () => now,
  );
}

/// Closes a meeting that was held without the live view, using its plan.
Meeting closeAsPlanned(Meeting meeting) => meeting.copyWith(
  startedAt: () => meeting.startedAt ?? meeting.start,
  endedAt: () => (meeting.startedAt ?? meeting.start).add(
    Duration(minutes: meeting.minutes),
  ),
);
