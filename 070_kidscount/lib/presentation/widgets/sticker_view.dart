import 'package:kidscount/core/core.dart';

const _pictures = <String, (IconData, Color)>{
  'flower': (Icons.local_florist_rounded, Color(0xFFEC4899)),
  'sun': (Icons.wb_sunny_rounded, Color(0xFFF59E0B)),
  'cloud': (Icons.cloud_rounded, Color(0xFF38BDF8)),
  'bee': (Icons.emoji_nature_rounded, Color(0xFFCA8A04)),
  'tree': (Icons.park_rounded, Color(0xFF16A34A)),
  'bunny': (Icons.cruelty_free_rounded, Color(0xFFA855F7)),
  'balloon': (Icons.celebration_rounded, Color(0xFFEF4444)),
  'cake': (Icons.cake_rounded, Color(0xFFDB2777)),
  'boat': (Icons.sailing_rounded, Color(0xFF0284C7)),
  'umbrella': (Icons.beach_access_rounded, Color(0xFFF97316)),
  'icecream': (Icons.icecream_rounded, Color(0xFFFB7185)),
  'car': (Icons.directions_car_rounded, Color(0xFFDC2626)),
  'bike': (Icons.pedal_bike_rounded, Color(0xFF059669)),
  'castle': (Icons.castle_rounded, Color(0xFF7C3AED)),
  'train': (Icons.train_rounded, Color(0xFF2563EB)),
  'plane': (Icons.flight_rounded, Color(0xFF0891B2)),
  'rocket': (Icons.rocket_launch_rounded, Color(0xFFE11D48)),
  'crown': (Icons.workspace_premium_rounded, Color(0xFFD97706)),
};

/// Sticker with a white rim, like cut from a sheet.
class StickerView extends StatelessWidget {
  const StickerView(this.stickerId, {super.key, required this.size});

  final String stickerId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) =
        _pictures[stickerId] ?? (Icons.star_rounded, const Color(0xFFF59E0B));
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            icon,
            size: size,
            color: Colors.white,
            shadows: [
              // A ring of white copies makes the rim.
              for (final (dx, dy) in const [
                (-1, 0),
                (1, 0),
                (0, -1),
                (0, 1),
                (-0.7, -0.7),
                (0.7, 0.7),
                (-0.7, 0.7),
                (0.7, -0.7),
              ])
                Shadow(
                  color: Colors.white,
                  offset: Offset(dx * size * 0.05, dy * size * 0.05),
                ),
              Shadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 5,
                offset: Offset(0, size * 0.08),
              ),
            ],
          ),
          Icon(icon, size: size * 0.96, color: color),
        ],
      ),
    );
  }
}
