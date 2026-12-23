import 'package:parkspot/core/core.dart';

import '../domain/booking.dart';
import '../domain/lot.dart';
import '../domain/session.dart';
import '../domain/vehicle.dart';
import '../domain/wallet.dart';
import 'mappers.dart';

/// Repositories for every collection the app stores.
abstract final class Repositories {
  static RestRepository<ParkingLot> lots(ApiClient api) => RestRepository(
    api: api,
    path: '/lots',
    fromJson: lotFromJson,
    toJson: lotToJson,
  );

  static RestRepository<Review> reviews(ApiClient api) => RestRepository(
    api: api,
    path: '/reviews',
    fromJson: reviewFromJson,
    toJson: reviewToJson,
  );

  static RestRepository<Vehicle> vehicles(ApiClient api) => RestRepository(
    api: api,
    path: '/vehicles',
    fromJson: vehicleFromJson,
    toJson: vehicleToJson,
  );

  static RestRepository<ParkingSession> sessions(ApiClient api) =>
      RestRepository(
        api: api,
        path: '/sessions',
        fromJson: sessionFromJson,
        toJson: sessionToJson,
      );

  static RestRepository<Booking> bookings(ApiClient api) => RestRepository(
    api: api,
    path: '/bookings',
    fromJson: bookingFromJson,
    toJson: bookingToJson,
  );

  static RestRepository<WalletEntry> wallet(ApiClient api) => RestRepository(
    api: api,
    path: '/wallet_entries',
    fromJson: entryFromJson,
    toJson: entryToJson,
  );

  static RestRepository<PaymentCard> cards(ApiClient api) => RestRepository(
    api: api,
    path: '/cards',
    fromJson: cardFromJson,
    toJson: cardToJson,
  );

  static RestRepository<ParkingPass> passes(ApiClient api) => RestRepository(
    api: api,
    path: '/passes',
    fromJson: passFromJson,
    toJson: passToJson,
  );
}
