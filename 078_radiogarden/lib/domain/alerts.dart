import 'package:radiogarden/core/core.dart';

import 'airwaves.dart';

enum AlertKind { onAir, soon, recorded, storage }

class Alert extends Equatable {
  const Alert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.targetId,
  });

  final String id;
  final AlertKind kind;
  final String title;
  final String body;

  /// Program or recording the alert opens.
  final String? targetId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId];
}

/// Followed shows on air or starting within [aheadHours], recordings finished
/// in the last three days and storage running out.
List<Alert> alertsFor(
  Airwaves air, {
  required DateTime now,
  required int aheadHours,
  required int limitMegabytes,
  Set<String> dismissed = const {},
}) {
  String day(DateTime d) => Fmt.pattern('yyMMddHHmm', d);
  final used = air.recordings.fold<double>(0, (sum, r) => sum + r.megabytes);
  return [
    for (final follow in air.follows)
      if (air.program(follow.id) case final program?)
        if (program.airingSince(now) case final since?)
          Alert(
            id: 'air-${program.id}-${day(since)}',
            kind: AlertKind.onAir,
            title: '${program.title} is on air',
            body:
                '${program.host} on ${air.station(program.stationId)?.name}, '
                'since ${Fmt.time(since)}.',
            targetId: program.id,
          )
        else if (program.nextStart(now).difference(now) <=
            Duration(hours: aheadHours))
          Alert(
            id: 'soon-${program.id}-${day(program.nextStart(now))}',
            kind: AlertKind.soon,
            title: '${program.title} at ${Fmt.time(program.nextStart(now))}',
            body:
                '${Fmt.weekday(program.nextStart(now))} on '
                '${air.station(program.stationId)?.name}.',
            targetId: program.id,
          ),
    for (final r in air.recordings)
      if (r.statusAt(now) == RecordingStatus.ready &&
          r.positionSeconds == 0 &&
          now.difference(r.endsAt) < const Duration(days: 3))
        Alert(
          id: 'rec-${r.id}',
          kind: AlertKind.recorded,
          title: '${r.title} is ready',
          body:
              'Recorded ${Fmt.weekday(r.startsAt)}, ${r.durationMinutes} min.',
          targetId: r.id,
        ),
    if (used >= limitMegabytes * 0.9)
      Alert(
        id: 'storage-${used.round()}',
        kind: AlertKind.storage,
        title: 'Recording space is running out',
        body: '${used.round()} of $limitMegabytes MB used.',
      ),
  ].where((alert) => !dismissed.contains(alert.id)).toList();
}
