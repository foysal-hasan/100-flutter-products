import 'package:showtime/core/core.dart';

import 'seed_movies.dart';
import 'seed_offers.dart';
import 'seed_reviews.dart';
import 'seed_tickets.dart';
import 'seed_venues.dart';

/// Initial contents of the mock backend. Dates are relative to launch.
final MockSeed mockSeed = {
  'movies': seedMovies,
  'cinemas': seedCinemas,
  'screenings': seedScreenings,
  'snacks': seedSnacks,
  'tickets': seedTickets,
  'reviews': seedReviews,
  'watchlist': seedWatchlist,
  'rewards': seedRewards,
  'promos': seedPromos,
  'cards': seedCards,
};
