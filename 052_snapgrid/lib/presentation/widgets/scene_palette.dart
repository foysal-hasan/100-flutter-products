import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';

/// Colours of one time of day: sky from top to horizon, far to near ground,
/// and the sun or moon.
typedef ScenePalette = ({List<Color> sky, Color far, Color near, Color sun});

const scenePalettes = <Light, ScenePalette>{
  Light.dawn: (
    sky: [Color(0xFF6E7FB8), Color(0xFFEBA99B), Color(0xFFFDE3C4)],
    far: Color(0xFFC08A96),
    near: Color(0xFF3F2D4B),
    sun: Color(0xFFFFF5DD),
  ),
  Light.day: (
    sky: [Color(0xFF3D8FD6), Color(0xFF9CCDF0), Color(0xFFE6F4FB)],
    far: Color(0xFF8DB6C8),
    near: Color(0xFF1F4A52),
    sun: Color(0xFFFFFFFF),
  ),
  Light.dusk: (
    sky: [Color(0xFF2C2560), Color(0xFFD9577A), Color(0xFFFFC46B)],
    far: Color(0xFF9C4A78),
    near: Color(0xFF1B1036),
    sun: Color(0xFFFFE9A8),
  ),
  Light.night: (
    sky: [Color(0xFF060B22), Color(0xFF16255A), Color(0xFF3E5A94)],
    far: Color(0xFF2B3F73),
    near: Color(0xFF050818),
    sun: Color(0xFFEFF3FF),
  ),
  Light.mist: (
    sky: [Color(0xFFAEBDC6), Color(0xFFD5DDDF), Color(0xFFF1F2EE)],
    far: Color(0xFFB4C2C6),
    near: Color(0xFF3C5157),
    sun: Color(0xFFFFFFFF),
  ),
};

extension PaletteDepth on ScenePalette {
  /// Ground colour from far (0) to near (1).
  Color depth(double t) => Color.lerp(far, near, t)!;
}
