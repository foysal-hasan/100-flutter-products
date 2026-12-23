import 'package:starchart/core/core.dart';

/// Persisted product preferences.
class SkySettings extends Equatable {
  const SkySettings({
    this.siteId = 'lisbon',
    this.isImperial = false,
    this.isRedLight = false,
    this.showLines = true,
    this.showNames = true,
    this.birthday,
  });

  final String siteId;

  /// Miles, pounds and Fahrenheit.
  final bool isImperial;

  /// Tints the whole app red to protect night vision.
  final bool isRedLight;

  /// Constellation lines on the sky map.
  final bool showLines;
  final bool showNames;

  /// For ages on other planets.
  final DateTime? birthday;

  SkySettings copyWith({
    String? siteId,
    bool? isImperial,
    bool? isRedLight,
    bool? showLines,
    bool? showNames,
    DateTime? birthday,
  }) => SkySettings(
    siteId: siteId ?? this.siteId,
    isImperial: isImperial ?? this.isImperial,
    isRedLight: isRedLight ?? this.isRedLight,
    showLines: showLines ?? this.showLines,
    showNames: showNames ?? this.showNames,
    birthday: birthday ?? this.birthday,
  );

  String distance(num km) =>
      isImperial ? '${Fmt.number(km * 0.621371)} mi' : '${Fmt.number(km)} km';

  String temperature(num celsius) => isImperial
      ? '${Fmt.number(celsius * 9 / 5 + 32)} F'
      : '${Fmt.number(celsius)} C';

  @override
  List<Object?> get props => [
    siteId,
    isImperial,
    isRedLight,
    showLines,
    showNames,
    birthday,
  ];
}
