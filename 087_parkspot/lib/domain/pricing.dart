import 'dart:math' as math;

import 'package:parkspot/core/core.dart';

/// Bills each started quarter hour, capped per 24-hour period.
int parkingCents(
  Duration parked, {
  required int hourlyCents,
  required int dailyCapCents,
}) {
  final seconds = math.max(0, parked.inSeconds);
  final quarters = math.max(1, (seconds / 900).ceil());
  final days = quarters ~/ 96;
  final remainder = (quarters % 96 * hourlyCents / 4).round();
  return days * dailyCapCents + math.min(dailyCapCents, remainder);
}

/// Share of a booking returned when it is cancelled at [now]: everything up to
/// an hour before the start, half until the start, nothing after it.
int refundCents({
  required int paidCents,
  required DateTime start,
  required DateTime now,
}) {
  final notice = start.difference(now);
  if (notice >= const Duration(hours: 1)) return paidCents;
  if (notice > Duration.zero) return (paidCents / 2).round();
  return 0;
}

/// How an amount is split between the wallet and a card.
typedef PaymentSplit = ({int walletCents, int cardCents});

PaymentSplit splitPayment(
  int amountCents, {
  required int balanceCents,
  required bool walletFirst,
}) {
  final wallet = walletFirst
      ? math.max(0, math.min(balanceCents, amountCents))
      : 0;
  return (walletCents: wallet, cardCents: amountCents - wallet);
}

String money(int cents) => Fmt.money(cents / 100);

/// `45 min`, `2 h` or `1 d 3 h 15 min`.
String spanLabel(Duration span) {
  final minutes = span.inMinutes;
  final parts = [
    if (minutes >= 1440) '${minutes ~/ 1440} d',
    if (minutes % 1440 >= 60) '${minutes % 1440 ~/ 60} h',
    if (minutes % 60 > 0) '${minutes % 60} min',
  ];
  return parts.isEmpty ? '0 min' : parts.join(' ');
}
