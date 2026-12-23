import 'package:snapgrid/core/core.dart';

enum Scene {
  peaks('Peaks'),
  ocean('Ocean'),
  dunes('Dunes'),
  city('City'),
  forest('Forest'),
  lake('Lake');

  const Scene(this.label);

  final String label;
}

/// Time of day, which sets the palette of a photo.
enum Light { dawn, day, dusk, night, mist }

/// Non-destructive edit. Every value runs from -1 to 1 except [vignette],
/// which runs from 0 to 1.
class Look extends Equatable {
  const Look({
    this.exposure = 0,
    this.contrast = 0,
    this.saturation = 0,
    this.warmth = 0,
    this.vignette = 0,
  });

  static const presets = <(String, Look)>[
    ('Original', Look()),
    ('Clay', Look(warmth: 0.45, contrast: 0.08, saturation: -0.12)),
    ('Coast', Look(warmth: -0.35, exposure: 0.08, saturation: 0.12)),
    ('Vivid', Look(contrast: 0.25, saturation: 0.45)),
    ('Faded', Look(contrast: -0.35, exposure: 0.12, saturation: -0.3)),
    ('Noir', Look(saturation: -1, contrast: 0.3, vignette: 0.55)),
    ('Ember', Look(warmth: 0.7, contrast: 0.2, vignette: 0.35)),
  ];

  final double exposure;
  final double contrast;
  final double saturation;
  final double warmth;
  final double vignette;

  Look copyWith({
    double? exposure,
    double? contrast,
    double? saturation,
    double? warmth,
    double? vignette,
  }) => Look(
    exposure: exposure ?? this.exposure,
    contrast: contrast ?? this.contrast,
    saturation: saturation ?? this.saturation,
    warmth: warmth ?? this.warmth,
    vignette: vignette ?? this.vignette,
  );

  /// 4x5 colour matrix combining saturation, contrast, exposure and warmth.
  List<double> get matrix {
    final s = 1 + saturation;
    final c = 1 + contrast;
    // Contrast pivots around mid grey, so black and white move apart.
    final shift = 127.5 * (1 - c) + exposure * 80;
    const r = 0.2126, g = 0.7152, b = 0.0722;
    List<double> row(int channel, double warm) => [
      for (final (i, weight) in const [r, g, b].indexed)
        (weight * (1 - s) + (i == channel ? s : 0)) * c,
      0,
      shift + warm,
    ];
    return [
      ...row(0, warmth * 28),
      ...row(1, warmth * 6),
      ...row(2, warmth * -28),
      0, 0, 0, 1, 0, //
    ];
  }

  @override
  List<Object?> get props => [exposure, contrast, saturation, warmth, vignette];
}

/// One photo: what it shows plus how it was edited.
class Photo extends Equatable {
  const Photo({
    required this.scene,
    required this.light,
    this.seed = 0,
    this.look = const Look(),
  });

  final Scene scene;
  final Light light;

  /// Varies the composition of the same scene.
  final int seed;
  final Look look;

  Photo withLook(Look value) =>
      Photo(scene: scene, light: light, seed: seed, look: value);

  @override
  List<Object?> get props => [scene, light, seed, look];
}
