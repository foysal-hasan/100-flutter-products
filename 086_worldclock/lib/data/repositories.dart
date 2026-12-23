import 'package:worldclock/core/core.dart';

import '../domain/alarm.dart';
import '../domain/city.dart';
import '../domain/meeting.dart';
import '../domain/person.dart';
import '../domain/timing.dart';
import 'mappers.dart';

/// Repositories for every collection the app stores.
abstract final class Repositories {
  static RestRepository<City> cities(ApiClient api) => RestRepository(
    api: api,
    path: '/cities',
    fromJson: cityFromJson,
    toJson: cityToJson,
  );

  static RestRepository<Person> people(ApiClient api) => RestRepository(
    api: api,
    path: '/people',
    fromJson: personFromJson,
    toJson: personToJson,
  );

  static RestRepository<Meeting> meetings(ApiClient api) => RestRepository(
    api: api,
    path: '/meetings',
    fromJson: meetingFromJson,
    toJson: meetingToJson,
  );

  static RestRepository<Alarm> alarms(ApiClient api) => RestRepository(
    api: api,
    path: '/alarms',
    fromJson: alarmFromJson,
    toJson: alarmToJson,
  );

  static RestRepository<TimerPreset> presets(ApiClient api) => RestRepository(
    api: api,
    path: '/timer_presets',
    fromJson: presetFromJson,
    toJson: presetToJson,
  );

  static RestRepository<StopwatchSession> sessions(ApiClient api) =>
      RestRepository(
        api: api,
        path: '/stopwatch_sessions',
        fromJson: sessionFromJson,
        toJson: sessionToJson,
      );
}
