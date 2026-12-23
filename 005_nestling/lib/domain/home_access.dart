import 'package:nestling/core/core.dart';

import 'furniture.dart';

enum FitVerdict {
  fits('Fits through'),
  tight('A tight fit'),
  blocked('Will not fit');

  const FitVerdict(this.label);

  final String label;
}

class FitCheck extends Equatable {
  const FitCheck(this.verdict, this.reason);

  final FitVerdict verdict;
  final String reason;

  @override
  List<Object?> get props => [verdict, reason];
}

/// The way from the van to the room.
class HomeAccess extends Entity {
  const HomeAccess({
    this.id = 'me',
    required this.doorCm,
    required this.stairsCm,
    required this.floor,
    required this.hasLift,
  });

  static const doorHeight = 200;

  /// Longest item a lift cabin takes.
  static const liftCm = 205;

  @override
  final String id;

  /// Narrowest door on the way.
  final int doorCm;
  final int stairsCm;
  final int floor;
  final bool hasLift;

  bool get usesStairs => floor > 0 && !hasLift;

  /// Checks every parcel against the door, then the lift or the stairs.
  FitCheck check(List<Parcel> parcels) {
    var tightest = 1000;
    for (final parcel in parcels) {
      final [short, middle, long] = parcel.sides;
      final spare = doorCm - short;
      if (spare < 0 || middle > doorHeight) {
        return FitCheck(
          FitVerdict.blocked,
          'The largest box is $short cm wide, your door is $doorCm cm',
        );
      }
      if (hasLift && floor > 0 && long > liftCm && short > stairsCm - 5) {
        return const FitCheck(
          FitVerdict.blocked,
          'Too long for a lift and too wide for the stairs',
        );
      }
      if (usesStairs && short > stairsCm - 5) {
        return FitCheck(
          FitVerdict.blocked,
          'The stairs leave no room for a box of $short cm',
        );
      }
      if (usesStairs && long > stairsCm * 2.6) {
        return FitCheck(
          FitVerdict.blocked,
          'A box of $long cm cannot turn on your stairs',
        );
      }
      if (spare < tightest) tightest = spare;
      if (usesStairs && stairsCm - 5 - short < tightest) {
        tightest = stairsCm - 5 - short;
      }
    }
    return tightest <= 6
        ? FitCheck(FitVerdict.tight, 'Only $tightest cm to spare')
        : FitCheck(FitVerdict.fits, '$tightest cm to spare at the narrowest');
  }

  /// Heavy pieces carried above the second floor need two more hands.
  double carryFee(int weightKg) =>
      usesStairs && floor > 2 && weightKg > 60 ? 35 : 0;

  @override
  List<Object?> get props => [id, doorCm, stairsCm, floor, hasLift];
}
