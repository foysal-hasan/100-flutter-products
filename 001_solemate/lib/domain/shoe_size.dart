/// Sizes are stored as EU and shown in the system the shopper prefers.
enum SizeSystem {
  eu('EU', 0),
  us('US', -33),
  uk('UK', -34);

  const SizeSystem(this.label, this._offset);

  final String label;
  final int _offset;

  String format(int eu) => '$label ${eu + _offset}';

  /// Size number without the system prefix.
  String number(int eu) => '${eu + _offset}';
}

/// How a model fits compared with its nominal size.
enum ShoeFit {
  small('Runs small', 1),
  trueToSize('True to size', 0),
  large('Runs large', -1);

  const ShoeFit(this.label, this.adjustment);

  final String label;

  /// Sizes to add to the measured size.
  final int adjustment;
}
