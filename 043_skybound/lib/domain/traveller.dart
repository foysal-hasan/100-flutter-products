import 'package:skybound/core/core.dart';

import 'fares.dart';

/// A saved person to book for.
class Traveller extends Entity {
  const Traveller({
    required this.id,
    required this.name,
    required this.birthDate,
    this.passport = '',
    this.passportExpiry,
    this.isMe = false,
  });

  @override
  final String id;
  final String name;
  final DateTime birthDate;
  final String passport;
  final DateTime? passportExpiry;
  final bool isMe;

  int ageOn(DateTime date) {
    final hadBirthday =
        date.month > birthDate.month ||
        (date.month == birthDate.month && date.day >= birthDate.day);
    return date.year - birthDate.year - (hadBirthday ? 0 : 1);
  }

  /// Fare type on the day of travel: infants are under 2, children under 12.
  PassengerType typeOn(DateTime date) => switch (ageOn(date)) {
    < 2 => PassengerType.infant,
    < 12 => PassengerType.child,
    _ => PassengerType.adult,
  };

  /// Problem with the document for a trip that ends on [date], or null.
  String? documentProblem(DateTime date) {
    if (passport.isEmpty || passportExpiry == null) {
      return 'Passport details missing';
    }
    if (passportExpiry!.isBefore(date)) return 'Passport expires before travel';
    if (passportExpiry!.isBefore(
      DateTime(date.year, date.month + 6, date.day),
    )) {
      return 'Passport valid for less than 6 months';
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id, name, birthDate, passport, passportExpiry, isMe, //
  ];
}
