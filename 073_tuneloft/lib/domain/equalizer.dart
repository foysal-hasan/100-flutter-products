import 'dart:math' as math;

import 'package:tuneloft/core/core.dart';

/// Five-band equalizer in decibels.
class Equalizer extends Equatable {
  const Equalizer({
    this.isOn = false,
    this.preset = 'Flat',
    this.gains = const [0, 0, 0, 0, 0],
  });

  static const bands = ['60', '250', '1k', '4k', '12k'];
  static const maxGain = 12.0;
  static const custom = 'Custom';

  static const presets = <String, List<double>>{
    'Flat': [0, 0, 0, 0, 0],
    'Bass boost': [8, 4, 0, 0, 1],
    'Vocal': [-3, 0, 5, 4, 0],
    'Acoustic': [3, 1, 1, 3, 4],
    'Late night': [-6, -2, 2, 0, -4],
    'Small speaker': [-4, 5, 3, 1, 2],
  };

  final bool isOn;
  final String preset;
  final List<double> gains;

  /// Volume reduction that keeps the loudest band from clipping.
  double get preamp => isOn ? -gains.fold<double>(0, math.max) : 0;

  Equalizer usePreset(String name) =>
      Equalizer(isOn: true, preset: name, gains: presets[name]!);

  /// Changes one band. Gains equal to a preset take its name again.
  Equalizer withBand(int band, double gain) {
    final next = [...gains];
    next[band] = gain.clamp(-maxGain, maxGain).roundToDouble();
    final match = presets.entries
        .where((e) => _same(e.value, next))
        .firstOrNull;
    return Equalizer(isOn: true, preset: match?.key ?? custom, gains: next);
  }

  Equalizer toggled() => Equalizer(isOn: !isOn, preset: preset, gains: gains);

  static bool _same(List<double> a, List<double> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  List<Object?> get props => [isOn, preset, gains];
}
