import 'package:worldclock/core/core.dart';

import '../domain/alarm.dart';
import '../domain/city.dart';
import '../domain/meeting.dart';
import '../domain/person.dart';
import '../domain/timing.dart';

List<int> _ints(Object? value) =>
    (value as List<dynamic>).map((v) => (v as num).toInt()).toList();

City cityFromJson(Json json) => City(
  id: json['id'] as String,
  name: json['name'] as String,
  country: json['country'] as String,
  offsetMinutes: (json['offsetMinutes'] as num).toInt(),
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  region: WorldRegion.values.byName(json['region'] as String),
  dst: DstRule.values.byName(json['dst'] as String),
  label: json['label'] as String? ?? '',
  pinned: json['pinned'] as bool? ?? false,
);

Json cityToJson(City city) => {
  'id': city.id,
  'name': city.name,
  'country': city.country,
  'offsetMinutes': city.offsetMinutes,
  'latitude': city.latitude,
  'longitude': city.longitude,
  'region': city.region.name,
  'dst': city.dst.name,
  'label': city.label,
  'pinned': city.pinned,
};

Person personFromJson(Json json) => Person(
  id: json['id'] as String,
  name: json['name'] as String,
  role: json['role'] as String,
  cityId: json['cityId'] as String,
  workStart: (json['workStart'] as num).toInt(),
  workEnd: (json['workEnd'] as num).toInt(),
  workdays: _ints(json['workdays']),
  notes: json['notes'] as String? ?? '',
);

Json personToJson(Person person) => {
  'id': person.id,
  'name': person.name,
  'role': person.role,
  'cityId': person.cityId,
  'workStart': person.workStart,
  'workEnd': person.workEnd,
  'workdays': person.workdays,
  'notes': person.notes,
};

Meeting meetingFromJson(Json json) => Meeting(
  id: json['id'] as String,
  title: json['title'] as String,
  startUtc: DateTime.parse(json['startUtc'] as String).toUtc(),
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  anchorCityId: json['anchorCityId'] as String,
  personIds: (json['personIds'] as List<dynamic>).cast<String>(),
  repeat: MeetingRepeat.values.byName(json['repeat'] as String),
  notes: json['notes'] as String? ?? '',
);

Json meetingToJson(Meeting meeting) => {
  'id': meeting.id,
  'title': meeting.title,
  'startUtc': meeting.startUtc.toIso8601String(),
  'durationMinutes': meeting.durationMinutes,
  'anchorCityId': meeting.anchorCityId,
  'personIds': meeting.personIds,
  'repeat': meeting.repeat.name,
  'notes': meeting.notes,
};

Alarm alarmFromJson(Json json) => Alarm(
  id: json['id'] as String,
  label: json['label'] as String,
  hour: (json['hour'] as num).toInt(),
  minute: (json['minute'] as num).toInt(),
  cityId: json['cityId'] as String,
  weekdays: _ints(json['weekdays']),
  isEnabled: json['isEnabled'] as bool,
);

Json alarmToJson(Alarm alarm) => {
  'id': alarm.id,
  'label': alarm.label,
  'hour': alarm.hour,
  'minute': alarm.minute,
  'cityId': alarm.cityId,
  'weekdays': alarm.weekdays,
  'isEnabled': alarm.isEnabled,
};

TimerPreset presetFromJson(Json json) => TimerPreset(
  id: json['id'] as String,
  label: json['label'] as String,
  seconds: (json['seconds'] as num).toInt(),
);

Json presetToJson(TimerPreset preset) => {
  'id': preset.id,
  'label': preset.label,
  'seconds': preset.seconds,
};

StopwatchSession sessionFromJson(Json json) => StopwatchSession(
  id: json['id'] as String,
  name: json['name'] as String,
  recordedAt: DateTime.parse(json['recordedAt'] as String),
  laps: [for (final ms in _ints(json['lapsMs'])) Duration(milliseconds: ms)],
);

Json sessionToJson(StopwatchSession session) => {
  'id': session.id,
  'name': session.name,
  'recordedAt': session.recordedAt.toIso8601String(),
  'lapsMs': [for (final lap in session.laps) lap.inMilliseconds],
};

Countdown countdownFromJson(Json json) => Countdown(
  id: json['id'] as String,
  label: json['label'] as String,
  total: Duration(milliseconds: (json['totalMs'] as num).toInt()),
  remaining: Duration(milliseconds: (json['remainingMs'] as num).toInt()),
  endsAt: json['endsAt'] == null
      ? null
      : DateTime.parse(json['endsAt'] as String),
);

Json countdownToJson(Countdown timer) => {
  'id': timer.id,
  'label': timer.label,
  'totalMs': timer.total.inMilliseconds,
  'remainingMs': timer.remaining.inMilliseconds,
  'endsAt': timer.endsAt?.toIso8601String(),
};
