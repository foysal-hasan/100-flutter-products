/// Refund terms chosen by the host.
enum CancelPolicy { flexible, moderate, strict }

extension CancelTerms on CancelPolicy {
  /// Share of the price returned when a stay that begins [checkIn] and was
  /// booked [bookedAt] is cancelled [now].
  double refundShare({
    required DateTime checkIn,
    required DateTime bookedAt,
    required DateTime now,
  }) {
    if (!now.isBefore(checkIn)) return 0;
    if (!now.isAfter(fullRefundUntil(checkIn: checkIn, bookedAt: bookedAt))) {
      return 1;
    }
    return switch (this) {
      CancelPolicy.flexible => 0,
      CancelPolicy.moderate => 0.5,
      CancelPolicy.strict =>
        now.isAfter(checkIn.subtract(const Duration(days: 7))) ? 0 : 0.5,
    };
  }

  /// Last moment for a full refund. Strict stays allow a 48-hour change of
  /// mind, as long as check-in is still two weeks away.
  DateTime fullRefundUntil({
    required DateTime checkIn,
    required DateTime bookedAt,
  }) {
    switch (this) {
      case CancelPolicy.flexible:
        return checkIn.subtract(const Duration(days: 1));
      case CancelPolicy.moderate:
        return checkIn.subtract(const Duration(days: 5));
      case CancelPolicy.strict:
        final grace = bookedAt.add(const Duration(hours: 48));
        final limit = checkIn.subtract(const Duration(days: 14));
        return grace.isBefore(limit) ? grace : limit;
    }
  }

  String get label => switch (this) {
    CancelPolicy.flexible => 'Flexible',
    CancelPolicy.moderate => 'Moderate',
    CancelPolicy.strict => 'Strict',
  };

  String get summary => switch (this) {
    CancelPolicy.flexible => 'Full refund up to 24 hours before check-in.',
    CancelPolicy.moderate =>
      'Full refund up to 5 days before check-in, then half.',
    CancelPolicy.strict =>
      'Full refund for 48 hours after booking when check-in is 14 days away. '
          'Half until 7 days before.',
  };
}
