import 'package:parcelo/core/core.dart';

import '../domain/address.dart';
import '../domain/claim.dart';
import '../domain/shipment.dart';
import 'mappers.dart';

/// Repositories for every collection the app stores.
abstract final class Repositories {
  static RestRepository<Shipment> shipments(ApiClient api) => RestRepository(
    api: api,
    path: '/shipments',
    fromJson: shipmentFromJson,
    toJson: shipmentToJson,
  );

  static RestRepository<Address> addresses(ApiClient api) => RestRepository(
    api: api,
    path: '/addresses',
    fromJson: addressFromJson,
    toJson: addressToJson,
  );

  static RestRepository<Claim> claims(ApiClient api) => RestRepository(
    api: api,
    path: '/claims',
    fromJson: claimFromJson,
    toJson: claimToJson,
  );
}
