import 'package:meetly/core/core.dart';

import '../domain/live_session.dart';

/// Remembers the running topic so a restart does not lose the clock.
class LiveSessionStore {
  const LiveSessionStore(this._services);

  final AppServices _services;

  String get _key => '${_services.namespace}.live';

  LiveSession? read() => switch (_services.preferences.getStringList(_key)) {
    [final meetingId, final topicId, final since] => LiveSession(
      meetingId: meetingId,
      topicId: topicId,
      since: DateTime.parse(since),
    ),
    _ => null,
  };

  void write(LiveSession? session) => session == null
      ? _services.preferences.remove(_key)
      : _services.preferences.setStringList(_key, [
          session.meetingId,
          session.topicId,
          session.since.toIso8601String(),
        ]);
}
