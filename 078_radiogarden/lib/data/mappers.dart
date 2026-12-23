import 'package:radiogarden/core/core.dart';

import '../domain/airwaves.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);
int _int(Object? value) => (value! as num).toInt();
double _double(Object? value) => (value! as num).toDouble();
Set<int> _days(Object? value) => (value! as List<dynamic>).cast<int>().toSet();

abstract final class StationMapper {
  static Station fromJson(Json j) => Station(
    id: j['id'] as String,
    name: j['name'] as String,
    city: j['city'] as String,
    genre: j['genre'] as String,
    frequency: _double(j['frequency']),
    color: _int(j['color']),
    tagline: j['tagline'] as String? ?? '',
    streamUrl: j['streamUrl'] as String? ?? '',
    presetSlot: (j['presetSlot'] as num?)?.toInt(),
    isCustom: j['isCustom'] as bool? ?? false,
  );

  static Json toJson(Station s) => {
    'id': s.id,
    'name': s.name,
    'city': s.city,
    'genre': s.genre,
    'frequency': s.frequency,
    'color': s.color,
    'tagline': s.tagline,
    'streamUrl': s.streamUrl,
    'presetSlot': s.presetSlot,
    'isCustom': s.isCustom,
  };
}

abstract final class CityMapper {
  static City fromJson(Json j) => City(
    id: j['id'] as String,
    country: j['country'] as String,
    latitude: _double(j['latitude']),
    longitude: _double(j['longitude']),
    utcOffsetMinutes: _int(j['utcOffsetMinutes']),
  );

  static Json toJson(City c) => {
    'id': c.id,
    'country': c.country,
    'latitude': c.latitude,
    'longitude': c.longitude,
    'utcOffsetMinutes': c.utcOffsetMinutes,
  };
}

abstract final class ProgramMapper {
  static Program fromJson(Json j) => Program(
    id: j['id'] as String,
    stationId: j['stationId'] as String,
    title: j['title'] as String,
    host: j['host'] as String,
    description: j['description'] as String,
    days: _days(j['days']),
    startMinute: _int(j['startMinute']),
    durationMinutes: _int(j['durationMinutes']),
  );

  static Json toJson(Program p) => {
    'id': p.id,
    'stationId': p.stationId,
    'title': p.title,
    'host': p.host,
    'description': p.description,
    'days': p.days.toList(),
    'startMinute': p.startMinute,
    'durationMinutes': p.durationMinutes,
  };
}

abstract final class FollowMapper {
  static Follow fromJson(Json j) => Follow(id: j['id'] as String);

  static Json toJson(Follow f) => {'id': f.id};
}

abstract final class TrackMapper {
  static Track fromJson(Json j) => Track(
    id: j['id'] as String,
    title: j['title'] as String,
    artist: j['artist'] as String,
    genre: j['genre'] as String,
  );

  static Json toJson(Track t) => {
    'id': t.id,
    'title': t.title,
    'artist': t.artist,
    'genre': t.genre,
  };
}

abstract final class SongMapper {
  static SavedSong fromJson(Json j) => SavedSong(
    track: TrackMapper.fromJson(j),
    stationId: j['stationId'] as String,
    savedAt: _date(j['savedAt']),
  );

  static Json toJson(SavedSong s) => {
    ...TrackMapper.toJson(s.track),
    'stationId': s.stationId,
    'savedAt': s.savedAt.toIso8601String(),
  };
}

abstract final class RecordingMapper {
  static Recording fromJson(Json j) => Recording(
    id: j['id'] as String,
    stationId: j['stationId'] as String,
    title: j['title'] as String,
    startsAt: _date(j['startsAt']),
    durationMinutes: _int(j['durationMinutes']),
    kbps: _int(j['kbps']),
    programId: j['programId'] as String?,
    positionSeconds: _int(j['positionSeconds'] ?? 0),
  );

  static Json toJson(Recording r) => {
    'id': r.id,
    'stationId': r.stationId,
    'title': r.title,
    'startsAt': r.startsAt.toIso8601String(),
    'durationMinutes': r.durationMinutes,
    'kbps': r.kbps,
    'programId': r.programId,
    'positionSeconds': r.positionSeconds,
  };
}

abstract final class SessionMapper {
  static Session fromJson(Json j) => Session(
    id: j['id'] as String,
    stationId: j['stationId'] as String,
    startedAt: _date(j['startedAt']),
    seconds: _int(j['seconds']),
  );

  static Json toJson(Session s) => {
    'id': s.id,
    'stationId': s.stationId,
    'startedAt': s.startedAt.toIso8601String(),
    'seconds': s.seconds,
  };
}

abstract final class AlarmMapper {
  static Alarm fromJson(Json j) => Alarm(
    id: j['id'] as String,
    minute: _int(j['minute']),
    days: _days(j['days']),
    stationId: j['stationId'] as String,
    label: j['label'] as String,
    isOn: j['isOn'] as bool,
    fadeSeconds: _int(j['fadeSeconds']),
  );

  static Json toJson(Alarm a) => {
    'id': a.id,
    'minute': a.minute,
    'days': a.days.toList(),
    'stationId': a.stationId,
    'label': a.label,
    'isOn': a.isOn,
    'fadeSeconds': a.fadeSeconds,
  };
}
