import 'package:pipeline_crm/core/core.dart';

class Contact extends Entity {
  const Contact({
    required this.id,
    required this.name,
    required this.companyId,
    required this.role,
    required this.email,
    required this.phone,
    this.isDecisionMaker = false,
  });

  @override
  final String id;
  final String name;
  final String companyId;
  final String role;
  final String email;
  final String phone;
  final bool isDecisionMaker;

  bool matches(String query) =>
      '$name $role $email'.toLowerCase().contains(query.toLowerCase());

  @override
  List<Object?> get props => [
    id,
    name,
    companyId,
    role,
    email,
    phone,
    isDecisionMaker,
  ];
}

/// Finds an existing contact with the same email or phone, ignoring case,
/// spacing and the record being edited.
Contact? findDuplicate(
  Iterable<Contact> contacts, {
  required String email,
  required String phone,
  String? exceptId,
}) {
  String digits(String value) => value.replaceAll(RegExp(r'\D'), '');
  final mail = email.trim().toLowerCase();
  final number = digits(phone);
  for (final contact in contacts) {
    if (contact.id == exceptId) continue;
    if (contact.email.toLowerCase() == mail ||
        (number.length >= 7 && digits(contact.phone) == number)) {
      return contact;
    }
  }
  return null;
}
