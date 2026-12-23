import 'dart:math' as math;

import 'package:artfolio/core/core.dart';

enum ArtStyle {
  orbits('Orbits'),
  waves('Waves'),
  mosaic('Mosaic'),
  flow('Flow'),
  truchet('Truchet'),
  petals('Petals');

  const ArtStyle(this.label);

  final String label;
}

/// Parameters that fully determine a generated image.
class ArtRecipe extends Equatable {
  const ArtRecipe({
    this.style = ArtStyle.orbits,
    this.seed = 1,
    this.hue = 210,
    this.density = 0.5,
    this.contrast = 0.5,
    this.inks = const [],
  });

  final ArtStyle style;

  /// From 0 to [maxSeed].
  final int seed;

  /// Degrees, from 0 to 360.
  final double hue;
  final double density;

  /// Zero is a pale ground, one a near-black ground.
  final double contrast;

  /// Fixed palette, ground first. Empty derives colours from [hue].
  final List<int> inks;

  static const maxSeed = 99999;

  /// Number of shapes along one axis.
  int get complexity => 4 + (density.clamp(0.0, 1.0) * 14).round();

  /// Ground colour followed by four inks.
  List<Color> get palette {
    if (inks.length == 5) return [for (final ink in inks) Color(ink)];
    final random = math.Random(seed);
    final dark = contrast.clamp(0.0, 1.0);
    final spread = 24 + dark * 90;
    return [
      HSLColor.fromAHSL(1, hue % 360, 0.3, 0.94 - dark * 0.84).toColor(),
      for (var i = 0; i < 4; i++)
        HSLColor.fromAHSL(
          1,
          (hue + (i == 3 ? 180 : i * spread / 2)) % 360,
          0.5 + random.nextDouble() * 0.3,
          0.34 + random.nextDouble() * 0.36,
        ).toColor(),
    ];
  }

  ArtRecipe copyWith({
    ArtStyle? style,
    int? seed,
    double? hue,
    double? density,
    double? contrast,
    List<int>? inks,
  }) => ArtRecipe(
    style: style ?? this.style,
    seed: seed ?? this.seed,
    hue: hue ?? this.hue,
    density: density ?? this.density,
    contrast: contrast ?? this.contrast,
    inks: inks ?? this.inks,
  );

  /// Eight relatives: the same style and palette family, new seeds and small
  /// shifts. The same recipe always yields the same relatives.
  List<ArtRecipe> variations() {
    final random = math.Random(seed * 31 + 7);
    double nudge(double value) =>
        (value + random.nextDouble() * 0.36 - 0.18).clamp(0, 1).toDouble();
    return [
      for (var i = 0; i < 8; i++)
        copyWith(
          seed: random.nextInt(maxSeed),
          hue: (hue + random.nextDouble() * 50 - 25) % 360,
          density: nudge(density),
          contrast: nudge(contrast),
        ),
    ];
  }

  /// Shareable text such as `AF1-waves-42-210-50-20`, with palette colours
  /// appended when fixed.
  String get code => [
    'AF1',
    style.name,
    seed,
    hue.round() % 360,
    (density * 100).round(),
    (contrast * 100).round(),
    for (final ink in inks) (ink & 0xFFFFFF).toRadixString(16).padLeft(6, '0'),
  ].join('-');

  /// Reads a [code], or returns null when it is malformed.
  static ArtRecipe? parse(String text) {
    final parts = text.trim().split('-');
    if ((parts.length != 6 && parts.length != 11) || parts.first != 'AF1') {
      return null;
    }
    final style = ArtStyle.values.asNameMap()[parts[1].toLowerCase()];
    final numbers = [for (final p in parts.sublist(2, 6)) int.tryParse(p)];
    final inks = [
      for (final p in parts.skip(6))
        p.length == 6 ? int.tryParse(p, radix: 16) : null,
    ];
    if (style == null || numbers.contains(null) || inks.contains(null)) {
      return null;
    }
    final [seed!, hue!, density!, contrast!] = numbers;
    if (seed < 0 ||
        seed > maxSeed ||
        hue < 0 ||
        hue >= 360 ||
        density < 0 ||
        density > 100 ||
        contrast < 0 ||
        contrast > 100) {
      return null;
    }
    return ArtRecipe(
      style: style,
      seed: seed,
      hue: hue.toDouble(),
      density: density / 100,
      contrast: contrast / 100,
      inks: [for (final ink in inks) 0xFF000000 | ink!],
    );
  }

  @override
  List<Object?> get props => [style, seed, hue, density, contrast, inks];
}

/// Saved set of a ground and four inks.
class ArtPalette extends Entity {
  const ArtPalette({
    required this.id,
    required this.name,
    required this.inks,
    this.isMine = false,
  });

  @override
  final String id;
  final String name;
  final List<int> inks;
  final bool isMine;

  @override
  List<Object?> get props => [id, name, inks, isMine];
}
