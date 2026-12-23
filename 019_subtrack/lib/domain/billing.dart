import 'package:subtrack/core/core.dart';

enum BillingCycle {
  weekly('Weekly', 0),
  monthly('Monthly', 1),
  quarterly('Quarterly', 3),
  halfYearly('Twice a year', 6),
  yearly('Yearly', 12);

  const BillingCycle(this.label, this.months);

  final String label;

  /// Calendar months between charges; zero for weekly billing.
  final int months;

  double get chargesPerYear => months == 0 ? 52 : 12 / months;
}

enum SubscriptionStatus {
  active('Active'),
  paused('Paused'),
  cancelled('Cancelled');

  const SubscriptionStatus(this.label);

  final String label;
}

enum SubscriptionCategory {
  video('Video', 0xFFDB2777),
  music('Music', 0xFF7C3AED),
  work('Work', 0xFF0EA5E9),
  fitness('Fitness', 0xFF16A34A),
  news('News', 0xFFEA8A00),
  cloud('Cloud', 0xFF0D9488),
  games('Games', 0xFF4F46E5),
  food('Food', 0xFFE0532F);

  const SubscriptionCategory(this.label, this.color);

  final String label;
  final int color;
}

class PriceChange extends Equatable {
  const PriceChange(this.from, this.price);

  final DateTime from;
  final double price;

  @override
  List<Object?> get props => [from, price];
}

/// A pause, resume or cancellation. [until] is the day billing restarts after a
/// pause, or the day access ends after a cancellation.
class StatusChange extends Equatable {
  const StatusChange(this.on, this.status, {this.until});

  final DateTime on;
  final SubscriptionStatus status;
  final DateTime? until;

  @override
  List<Object?> get props => [on, status, until];
}
