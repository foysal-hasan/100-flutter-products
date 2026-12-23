import 'package:solemate/core/core.dart';

import 'shoe_size.dart';
import 'sneaker.dart';

enum FootWidth {
  narrow('Narrow', 0),
  regular('Regular', 0),
  wide('Wide', 0.5);

  const FootWidth(this.label, this.allowance);

  final String label;

  /// EU sizes added for comfort.
  final double allowance;
}

/// The shopper's foot measurements, used to recommend a size per model.
class FitProfile extends Entity {
  const FitProfile({
    this.id = 'me',
    required this.footLengthCm,
    this.width = FootWidth.regular,
  });

  static const minLength = 22.0;
  static const maxLength = 31.0;

  @override
  final String id;
  final double footLengthCm;
  final FootWidth width;

  /// Paris-point size: two thirds of a centimetre per size, 1.5 cm toe room.
  int get baseSize => _clamp((footLengthCm + 1.5) * 1.5 + width.allowance);

  int sizeFor(ShoeFit fit) => (baseSize + fit.adjustment).clamp(
    Sneaker.allSizes.first,
    Sneaker.allSizes.last,
  );

  static int _clamp(double size) =>
      size.round().clamp(Sneaker.allSizes.first, Sneaker.allSizes.last);

  @override
  List<Object?> get props => [id, footLengthCm, width];
}
