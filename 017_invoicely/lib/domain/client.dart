import 'package:invoicely/core/core.dart';

class Client extends Entity {
  const Client({
    required this.id,
    required this.name,
    required this.company,
    required this.email,
    this.phone = '',
    this.address = '',
    this.hourlyRate = 0,
    this.termDays = 14,
  });

  @override
  final String id;
  final String name;
  final String company;
  final String email;
  final String phone;
  final String address;

  /// Default rate for new time entries.
  final double hourlyRate;

  /// Days until an invoice for this client is due.
  final int termDays;

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return '$name $company $email'.toLowerCase().contains(needle);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    company,
    email,
    phone,
    address,
    hourlyRate,
    termDays,
  ];
}
