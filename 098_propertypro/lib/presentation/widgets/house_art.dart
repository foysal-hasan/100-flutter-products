import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import 'room_painter.dart';
import 'facade_painter.dart';

/// Illustrated picture of a home. Scene 0 is the street view; 1 to 3 are the
/// living room, kitchen and bedroom.
class HouseArt extends StatelessWidget {
  const HouseArt(this.home, {super.key, this.scene = 0, this.radius = 0});

  static const scenes = ['Street view', 'Living room', 'Kitchen', 'Bedroom'];

  final Property home;
  final int scene;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final seed = home.id.codeUnits.fold(7, (h, c) => h * 31 + c) % 1000;
    return Semantics(
      label: '${scenes[scene]} of ${home.title}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          size: Size.infinite,
          painter: scene == 0
              ? FacadePainter(home.type, seed, large: home.sqft > 2300)
              : RoomPainter(scene, seed),
        ),
      ),
    );
  }
}
