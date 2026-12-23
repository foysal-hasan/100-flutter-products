import 'package:showtime/core/core.dart';

import 'box_office.dart';

enum AlertKind { reminder, nowShowing, review, reward }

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

  /// Ticket or film the alert opens.
  final String? targetId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId];
}

/// Inbox contents: visits within [reminderHours], saved films that opened in
/// the last month, unreviewed films from the last month and affordable rewards.
List<Alert> alertsFor(
  BoxOffice office, {
  required DateTime now,
  required int reminderHours,
  List<Reward> rewards = const [],
  Set<String> dismissed = const {},
}) {
  final month = now.subtract(const Duration(days: 30));
  final reviewed = <String>{};
  final affordable =
      rewards.where((r) => r.points <= office.loyalty.balance).toList()
        ..sort((a, b) => b.points.compareTo(a.points));
  return [
    for (final ticket in office.upcoming(now))
      if (ticket.startsAt.difference(now) <= Duration(hours: reminderHours))
        Alert(
          id: 'reminder-${ticket.id}',
          kind: AlertKind.reminder,
          title:
              '${office.movie(ticket.movieId)?.title ?? 'Your film'} at '
              '${Fmt.time(ticket.startsAt)}',
          body:
              '${Fmt.weekday(ticket.startsAt)}, '
              '${office.cinema(ticket.cinemaId)?.name}, screen ${ticket.screen}. '
              'Seats ${ticket.seats.join(', ')}.',
          targetId: ticket.id,
        ),
    for (final item in office.watchlist)
      if (office.movie(item.id) case final movie?)
        if (movie.isReleased(now) && movie.releaseDate.isAfter(month))
          Alert(
            id: 'showing-${movie.id}',
            kind: AlertKind.nowShowing,
            title: '${movie.title} is in cinemas',
            body: 'You saved it. It opened ${Fmt.dayMonth(movie.releaseDate)}.',
            targetId: movie.id,
          ),
    for (final ticket in office.watched(now))
      if (ticket.startsAt.isAfter(month) &&
          office.myReview(ticket.movieId) == null &&
          reviewed.add(ticket.movieId))
        Alert(
          id: 'review-${ticket.movieId}',
          kind: AlertKind.review,
          title: 'How was ${office.movie(ticket.movieId)?.title}?',
          body:
              'You saw it on ${Fmt.weekday(ticket.startsAt)}. Leave a review.',
          targetId: ticket.movieId,
        ),
    if (affordable.isNotEmpty)
      Alert(
        id: 'reward-${affordable.first.id}',
        kind: AlertKind.reward,
        title: '${affordable.first.name} is yours to claim',
        body:
            'You have ${Fmt.number(office.loyalty.balance)} points. Use them '
            'at checkout.',
      ),
  ].where((alert) => !dismissed.contains(alert.id)).toList();
}
