import 'package:packlight/core/core.dart';

import 'checks.dart';
import 'trip.dart';

enum ReminderKind { task, airport, pack, lastMinute, goHome, review }

class Reminder extends Equatable {
  const Reminder({
    required this.id,
    required this.kind,
    required this.tripId,
    required this.title,
    required this.body,
  });

  final String id;
  final ReminderKind kind;
  final String tripId;
  final String title;
  final String body;

  @override
  List<Object?> get props => [id, kind, tripId, title, body];
}

/// Open points over all trips, soonest departure first. [leadDays] is how early
/// packing reminders begin.
List<Reminder> remindersFor(
  List<Trip> trips, {
  required DateTime now,
  int leadDays = 7,
}) {
  final result = <Reminder>[];
  final sorted = [...trips]..sort((a, b) => a.departs.compareTo(b.departs));
  for (final trip in sorted) {
    void add(ReminderKind kind, String key, String title, String body) =>
        result.add(
          Reminder(
            id: '${kind.name}-${trip.id}-$key',
            kind: kind,
            tripId: trip.id,
            title: title,
            body: body,
          ),
        );
    final wait = trip.daysUntil(now);
    final left = trip.items.length - trip.packedCount;
    switch (trip.phase(now)) {
      case TripPhase.planning:
        for (final task in trip.tasks) {
          if (task.isDone || wait > task.daysBefore) continue;
          final late = task.daysBefore - wait;
          add(
            ReminderKind.task,
            task.id,
            task.title,
            late == 0
                ? 'Due today for ${trip.name}'
                : 'Was due $late ${late == 1 ? 'day' : 'days'} ago for '
                      '${trip.name}',
          );
        }
        if (wait > leadDays) continue;
        final issues = checkTrip(trip).length;
        if (issues > 0) {
          add(
            ReminderKind.airport,
            '$issues',
            'Airport check for ${trip.name}',
            issues == 1
                ? 'One thing would not get through.'
                : '$issues things would not get through.',
          );
        }
        if (left > 0) {
          add(
            ReminderKind.pack,
            '$left-$wait',
            wait == 1
                ? '${trip.name} starts tomorrow'
                : '${trip.name} in $wait days',
            '$left ${left == 1 ? 'item' : 'items'} still to pack.',
          );
        }
      case TripPhase.away:
        final morning = trip.items.where((i) => i.isLastMinute && !i.isPacked);
        if (wait == 0 && morning.isNotEmpty) {
          add(
            ReminderKind.lastMinute,
            '$wait',
            'Leaving today',
            'Last things in: ${morning.map((i) => i.name).join(', ')}.',
          );
        } else if (!trip.isReturning &&
            trip.returns.difference(now.dateOnly).inDays <= 1) {
          add(
            ReminderKind.goHome,
            'home',
            'Time to pack for home',
            'Run through the list of ${trip.name} again.',
          );
        }
      case TripPhase.home:
        if (!trip.isReviewed) {
          add(
            ReminderKind.review,
            'review',
            'What did you really use?',
            'Two minutes on ${trip.name} make the next bag lighter.',
          );
        }
    }
  }
  return result;
}
