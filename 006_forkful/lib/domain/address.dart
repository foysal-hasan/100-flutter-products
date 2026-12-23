import 'package:forkful/core/core.dart' show Entity;

enum AddressKind { home, work, other }

class Address extends Entity {
  const Address({
    required this.id,
    required this.kind,
    required this.label,
    required this.street,
    required this.details,
    required this.instructions,
    required this.isDefault,
  });

  @override
  final String id;
  final AddressKind kind;
  final String label;
  final String street;

  /// Flat, floor or buzzer.
  final String details;
  final String instructions;
  final bool isDefault;

  String get oneLine => details.isEmpty ? street : '$street, $details';

  Address copyWith({bool? isDefault}) => Address(
    id: id,
    kind: kind,
    label: label,
    street: street,
    details: details,
    instructions: instructions,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    kind,
    label,
    street,
    details,
    instructions,
    isDefault,
  ];
}
