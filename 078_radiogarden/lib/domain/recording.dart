import 'package:radiogarden/core/core.dart';

enum RecordingStatus {
  scheduled('Scheduled'),
  recording('Recording now'),
  ready('Ready to play');

  const RecordingStatus(this.label);

  final String label;
}

class Recording extends Entity {
  const Recording({
    required this.id,
    required this.stationId,
    required this.title,
    required this.startsAt,
    required this.durationMinutes,
    required this.kbps,
    this.programId,
    this.positionSeconds = 0,
  });

  @override
  final String id;
  final String stationId;
  final String title;
  final DateTime startsAt;
  final int durationMinutes;
  final int kbps;
  final String? programId;

  /// Where playback stopped.
  final int positionSeconds;

  DateTime get endsAt => startsAt.add(Duration(minutes: durationMinutes));

  double get megabytes =>
      megabytesFor(Duration(minutes: durationMinutes), kbps);

  RecordingStatus statusAt(DateTime now) => startsAt.isAfter(now)
      ? RecordingStatus.scheduled
      : endsAt.isAfter(now)
      ? RecordingStatus.recording
      : RecordingStatus.ready;

  bool overlaps(Recording other) =>
      startsAt.isBefore(other.endsAt) && endsAt.isAfter(other.startsAt);

  Recording at(int seconds) => Recording(
    id: id,
    stationId: stationId,
    title: title,
    startsAt: startsAt,
    durationMinutes: durationMinutes,
    kbps: kbps,
    programId: programId,
    positionSeconds: seconds.clamp(0, durationMinutes * 60),
  );

  @override
  List<Object?> get props => [
    id,
    stationId,
    title,
    startsAt,
    durationMinutes,
    positionSeconds,
  ];
}

/// Stream size in megabytes.
double megabytesFor(Duration duration, int kbps) =>
    duration.inSeconds * kbps / 8 / 1000;

/// Why [request] cannot be scheduled, or null. There is one tuner, so
/// recordings may touch but not overlap.
String? recordingProblem(
  Recording request,
  List<Recording> existing, {
  required DateTime now,
  required int limitMegabytes,
}) {
  if (!request.endsAt.isAfter(now)) return 'This time has already passed';
  for (final other in existing) {
    if (other.id != request.id && other.overlaps(request)) {
      return 'Overlaps with ${other.title} at ${Fmt.time(other.startsAt)}';
    }
  }
  final used = existing
      .where((r) => r.id != request.id)
      .fold<double>(0, (sum, r) => sum + r.megabytes);
  return used + request.megabytes > limitMegabytes
      ? 'Not enough space. Delete a recording or raise the limit.'
      : null;
}
