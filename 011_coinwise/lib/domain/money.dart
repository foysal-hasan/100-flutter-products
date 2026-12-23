/// Rounds to whole cents, so sums never drift by binary fractions.
double cents(num value) => (value * 100).round() / 100;

/// Sum of [values] in whole cents.
double sumCents(Iterable<double> values) =>
    values.fold<int>(0, (total, v) => total + (v * 100).round()) / 100;
