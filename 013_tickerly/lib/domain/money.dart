/// Rounds to whole cents, so cash never drifts by binary fractions.
double cents(num value) => (value * 100).round() / 100;
