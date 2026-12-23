import 'dart:math' as math;

import 'package:showtime/core/core.dart';

import 'cinema.dart';
import 'pricing.dart';
import 'ticket.dart';

enum Tier {
  member('Member', 0, 1),
  silver('Silver', 1500, 1.25),
  gold('Gold', 5000, 1.5);

  const Tier(this.label, this.threshold, this.multiplier);

  final String label;

  /// Points earned within a year to reach the tier.
  final int threshold;
  final double multiplier;

  bool get waivesFees => this == Tier.gold;

  Tier? get next => this == gold ? null : values[index + 1];
}

enum RewardKind { snack, ticket }

class Reward extends Entity {
  const Reward({
    required this.id,
    required this.name,
    required this.detail,
    required this.points,
    required this.kind,
    this.snackId,
  });

  @override
  final String id;
  final String name;
  final String detail;
  final int points;
  final RewardKind kind;

  /// Snack covered by a [RewardKind.snack] reward.
  final String? snackId;

  /// Value taken off an order: the free snack, or the dearest ticket. Zero when
  /// the order does not contain what the reward covers.
  int discountCents({
    required Screening screening,
    required Map<Fare, int> fares,
    required Map<Snack, int> snacks,
  }) => switch (kind) {
    RewardKind.snack =>
      snacks.entries
              .where((e) => e.key.id == snackId && e.value > 0)
              .firstOrNull
              ?.key
              .cents ??
          0,
    RewardKind.ticket =>
      fares.entries
          .where((e) => e.value > 0)
          .map((e) => Pricing.fareCents(e.key, screening))
          .fold(0, math.max),
  };

  @override
  List<Object?> get props => [id, name, points, kind, snackId];
}

/// Points derived from bookings, so a cancellation settles both what it earned
/// and what it spent.
class Loyalty {
  Loyalty(Iterable<Ticket> tickets)
    : _active = tickets.where((t) => !t.isCancelled).toList();

  final List<Ticket> _active;

  int get balance =>
      _active.fold(0, (sum, t) => sum + t.pointsEarned - t.pointsSpent);

  /// Points earned in the twelve months before [now].
  int earnedInYear(DateTime now) {
    final from = DateTime(now.year - 1, now.month, now.day);
    return _active
        .where((t) => t.bookedAt.isAfter(from))
        .fold(0, (sum, t) => sum + t.pointsEarned);
  }

  Tier tier(DateTime now) =>
      Tier.values.lastWhere((tier) => earnedInYear(now) >= tier.threshold);

  /// Ten points per dollar, times the tier multiplier.
  static int pointsFor(int cents, Tier tier) =>
      (cents ~/ 100 * 10 * tier.multiplier).floor();
}
