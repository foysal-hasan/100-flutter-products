import 'package:equatable/equatable.dart';

/// State of the vault lock. The PIN hides documents inside the app; it does
/// not encrypt them.
class PinLock extends Equatable {
  const PinLock({
    this.digest,
    this.failures = 0,
    this.blockedUntil,
    this.unlockedAt,
  });

  static const maxFailures = 5;
  static const blockFor = Duration(seconds: 30);

  /// Null until a PIN is chosen.
  final int? digest;
  final int failures;
  final DateTime? blockedUntil;
  final DateTime? unlockedAt;

  bool get hasPin => digest != null;

  bool isBlockedAt(DateTime now) =>
      blockedUntil != null && now.isBefore(blockedUntil!);

  /// Open for [minutes] after a correct PIN.
  bool isOpenAt(DateTime now, int minutes) =>
      unlockedAt != null &&
      now.difference(unlockedAt!) < Duration(minutes: minutes);

  PinLock choose(String pin, DateTime now) =>
      PinLock(digest: digestOf(pin), unlockedAt: now);

  /// Checks [pin]. Every fifth wrong attempt blocks the keypad for a while.
  PinLock attempt(String pin, DateTime now) {
    if (isBlockedAt(now)) return this;
    if (digestOf(pin) == digest) {
      return PinLock(digest: digest, unlockedAt: now);
    }
    final count = failures + 1;
    return PinLock(
      digest: digest,
      failures: count % maxFailures,
      blockedUntil: count >= maxFailures ? now.add(blockFor) : null,
    );
  }

  PinLock close() =>
      PinLock(digest: digest, failures: failures, blockedUntil: blockedUntil);

  static int digestOf(String pin) =>
      pin.codeUnits.fold(91, (hash, unit) => (hash * 131 + unit) & 0x3fffffff);

  @override
  List<Object?> get props => [digest, failures, blockedUntil, unlockedAt];
}

/// Why [pin] is too easy to guess, or null when it is acceptable.
String? pinProblem(String pin) {
  if (!RegExp(r'^\d{4}$').hasMatch(pin)) return 'Use four digits';
  final digits = pin.codeUnits;
  final steps = {
    for (var i = 1; i < digits.length; i++) digits[i] - digits[i - 1],
  };
  final isRow = steps.length == 1 && const {-1, 0, 1}.contains(steps.first);
  return isRow ? 'Too easy to guess' : null;
}
