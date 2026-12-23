import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import 'home_painter.dart';

/// Illustrated exterior of a listing. The building follows its type.
class HomeArt extends StatelessWidget {
  const HomeArt(this.listing, {super.key, this.radius = 0, this.child});

  final Listing listing;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: HomePainter(
        Color(listing.color),
        listing.type,
        int.tryParse(listing.id) ?? 0,
      ),
      child: child ?? const SizedBox.expand(),
    ),
  );
}
