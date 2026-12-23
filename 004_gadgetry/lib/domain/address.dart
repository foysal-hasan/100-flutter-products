import 'package:gadgetry/core/core.dart';

/// A saved delivery address. At most one is the default.
class Address extends Entity {
  const Address({
    required this.id,
    required this.label,
    required this.recipient,
    required this.street,
    required this.city,
    required this.postcode,
    this.isDefault = false,
  });

  @override
  final String id;
  final String label;
  final String recipient;
  final String street;
  final String city;
  final String postcode;
  final bool isDefault;

  String get oneLine => '$street, $city $postcode';

  Address copyWith({bool? isDefault}) => Address(
    id: id,
    label: label,
    recipient: recipient,
    street: street,
    city: city,
    postcode: postcode,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    label,
    recipient,
    street,
    city,
    postcode,
    isDefault,
  ];
}

/// The default address, or the first one when none is marked.
Address? preferredAddress(List<Address> addresses) =>
    addresses.where((a) => a.isDefault).firstOrNull ?? addresses.firstOrNull;

/// UK-style and numeric postcodes: 3 to 8 letters, digits or spaces with at
/// least one digit.
String? validatePostcode(String? value) {
  final text = value?.trim() ?? '';
  return RegExp(
        r'^(?=.*\d)[A-Za-z0-9][A-Za-z0-9 -]{1,6}[A-Za-z0-9]$',
      ).hasMatch(text)
      ? null
      : 'Enter a valid postcode';
}
