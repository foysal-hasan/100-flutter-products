import 'package:stayza/core/core.dart';

import 'seed_guest.dart';
import 'seed_listings.dart';
import 'seed_reviews.dart';

final MockSeed mockSeed = {
  'listings': seedListings,
  'bookings': seedBookings,
  'reviews': seedReviews,
  'wishlists': seedWishlists,
  'conversations': seedConversations,
};
