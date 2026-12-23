import 'cinema.dart';
import 'loyalty.dart';
import 'seating.dart';
import 'social.dart';
import 'ticket.dart';

export 'cinema.dart';
export 'loyalty.dart';
export 'pricing.dart';
export 'seating.dart';
export 'social.dart';
export 'ticket.dart';

/// Read-only view joining every collection the screens need.
class BoxOffice {
  BoxOffice({
    required this.movies,
    this.cinemas = const [],
    this.screenings = const [],
    this.tickets = const [],
    this.reviews = const [],
    this.watchlist = const [],
  });

  final List<Movie> movies;
  final List<Cinema> cinemas;
  final List<Screening> screenings;
  final List<Ticket> tickets;
  final List<Review> reviews;
  final List<WatchItem> watchlist;

  late final loyalty = Loyalty(tickets);

  Movie? movie(String id) => movies.where((m) => m.id == id).firstOrNull;

  Cinema? cinema(String id) => cinemas.where((c) => c.id == id).firstOrNull;

  Screening? screening(String id) =>
      screenings.where((s) => s.id == id).firstOrNull;

  bool isWatchlisted(String movieId) => watchlist.any((w) => w.id == movieId);

  List<Movie> nowShowing(DateTime now) =>
      movies.where((m) => m.isReleased(now)).toList();

  List<Movie> comingSoon(DateTime now) =>
      movies.where((m) => !m.isReleased(now)).toList()
        ..sort((a, b) => a.releaseDate.compareTo(b.releaseDate));

  /// Screenings on [day], earliest first.
  List<Screening> schedule(
    DateTime day, {
    String? movieId,
    String? cinemaId,
    ScreenFormat? format,
  }) =>
      screenings
          .where(
            (s) =>
                s.startsAt.year == day.year &&
                s.startsAt.month == day.month &&
                s.startsAt.day == day.day &&
                (movieId == null || s.movieId == movieId) &&
                (cinemaId == null || s.cinemaId == cinemaId) &&
                (format == null || s.format == format),
          )
          .toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  SeatMap seatMap(Screening screening) => SeatMap(screening, tickets);

  /// The user's ticket whose film overlaps [screening], if any.
  Ticket? clashWith(Screening screening, DateTime now) {
    final end = screening.startsAt.add(
      Duration(minutes: movie(screening.movieId)?.minutes ?? 0),
    );
    return tickets
        .where(
          (t) =>
              t.isUpcoming(now) &&
              t.startsAt.isBefore(end) &&
              t.endsAt.isAfter(screening.startsAt),
        )
        .firstOrNull;
  }

  List<Ticket> watched(DateTime now) =>
      tickets.where((t) => t.isWatched(now)).toList()
        ..sort((a, b) => b.startsAt.compareTo(a.startsAt));

  List<Ticket> upcoming(DateTime now) =>
      tickets.where((t) => t.isUpcoming(now) || t.isPlaying(now)).toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  List<Review> reviewsOf(String movieId) =>
      reviews.where((r) => r.movieId == movieId).toList()..sort(
        (a, b) => a.isMine == b.isMine
            ? b.createdAt.compareTo(a.createdAt)
            : a.isMine
            ? -1
            : 1,
      );

  Review? myReview(String movieId) =>
      reviews.where((r) => r.movieId == movieId && r.isMine).firstOrNull;

  /// Only people who saw a film here may review it.
  bool canReview(String movieId, DateTime now) =>
      tickets.any((t) => t.movieId == movieId && t.isWatched(now));

  /// Audience average including the user's own rating.
  double ratingOf(Movie movie) {
    final mine = myReview(movie.id);
    return mine == null
        ? movie.rating
        : (movie.rating * movie.ratingCount + mine.stars) /
              (movie.ratingCount + 1);
  }
}
