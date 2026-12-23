import 'package:meetly/core/core.dart';

import '../../data/live_session_store.dart';
import '../../domain/live_session.dart';
import '../../domain/meeting.dart';

/// Runs one meeting at a time and books topic times on it.
class LiveCubit extends Cubit<LiveSession?> {
  LiveCubit(this._store, this._meetings) : super(_store.read());

  final LiveSessionStore _store;
  final CollectionCubit<Meeting> _meetings;

  /// Starts or resumes [meeting]. A running one is paused first.
  void start(Meeting meeting) {
    if (state?.meetingId == meeting.id) return;
    pause();
    _apply(beginMeeting(meeting, DateTime.now()));
  }

  /// Finishes the current topic and opens the next, or jumps to [topicId].
  void next({String? topicId}) {
    final session = state;
    final meeting = _meetings.byId(session?.meetingId ?? '');
    if (session == null || meeting == null) return;
    _apply(
      moveOn(
        meeting,
        session,
        DateTime.now(),
        finish: topicId == null,
        topicId: topicId,
      ),
    );
  }

  /// Books the running topic without closing the meeting.
  void pause() {
    final session = state;
    final meeting = _meetings.byId(session?.meetingId ?? '');
    if (session != null && meeting != null) {
      final (booked, _) = moveOn(
        meeting,
        session,
        DateTime.now(),
        finish: false,
        topicId: session.topicId,
      );
      _meetings.update(booked);
    }
    _set(null);
  }

  void end(Meeting meeting) {
    final session = state?.meetingId == meeting.id ? state : null;
    _meetings.update(endMeeting(meeting, session, DateTime.now()));
    if (session != null) _set(null);
  }

  void _apply((Meeting, LiveSession) next) {
    _meetings.update(next.$1);
    _set(next.$2);
  }

  void _set(LiveSession? session) {
    _store.write(session);
    emit(session);
  }
}
