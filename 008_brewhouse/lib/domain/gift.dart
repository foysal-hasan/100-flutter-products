import 'package:brewhouse/core/core.dart' show Entity;

/// Credit sent to a friend as a code.
class Gift extends Entity {
  const Gift({
    required this.id,
    required this.code,
    required this.amount,
    required this.person,
    required this.message,
    required this.createdAt,
    required this.isIncoming,
    this.redeemedAt,
  });

  static const amounts = [500, 1000, 2000, 3000];
  static const lifetime = Duration(days: 365);

  @override
  final String id;
  final String code;
  final int amount;

  /// Recipient for sent gifts, sender for received ones.
  final String person;
  final String message;
  final DateTime createdAt;
  final bool isIncoming;
  final DateTime? redeemedAt;

  /// Why the gift cannot be added to the card, or null when it can.
  String? redeemProblem(DateTime now) {
    if (redeemedAt != null) return 'This code was already used';
    if (!isIncoming) return 'You cannot redeem your own gift';
    if (now.difference(createdAt) > lifetime) return 'This code has expired';
    return null;
  }

  Gift redeem(DateTime at) => Gift(
    id: id,
    code: code,
    amount: amount,
    person: person,
    message: message,
    createdAt: createdAt,
    isIncoming: isIncoming,
    redeemedAt: at,
  );

  /// Readable code without ambiguous characters.
  static String codeFrom(int seed) {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var n = seed.abs();
    final chars = <String>[];
    for (var i = 0; i < 8; i++) {
      chars.add(letters[n % letters.length]);
      n = n ~/ letters.length + (i + 1) * 7919;
    }
    return '${chars.take(4).join()}-${chars.skip(4).join()}';
  }

  @override
  List<Object?> get props => [
    id,
    code,
    amount,
    person,
    message,
    createdAt,
    isIncoming,
    redeemedAt,
  ];
}
