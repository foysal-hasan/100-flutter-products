import 'package:parcelo/core/core.dart';

class Address extends Entity {
  const Address({
    required this.id,
    required this.name,
    required this.street,
    required this.town,
    required this.postcode,
    this.phone = '',
    this.isHome = false,
  });

  @override
  final String id;
  final String name;
  final String street;
  final String town;
  final String postcode;
  final String phone;

  /// Sender address of outgoing parcels. One address holds it at a time.
  final bool isHome;

  Address asHome(bool isHome) => Address(
    id: id,
    name: name,
    street: street,
    town: town,
    postcode: postcode,
    phone: phone,
    isHome: isHome,
  );

  @override
  List<Object?> get props => [id, name, street, town, postcode, phone, isHome];
}

class PickupPoint {
  const PickupPoint({
    required this.name,
    required this.street,
    required this.hours,
    required this.metres,
  });

  final String name;
  final String street;
  final String hours;
  final int metres;
}
