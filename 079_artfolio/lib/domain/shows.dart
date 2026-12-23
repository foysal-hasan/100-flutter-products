import 'package:artfolio/core/core.dart';

import 'recipe.dart';

enum ShowPhase {
  upcoming('Opens soon'),
  open('Open now'),
  closed('Closed');

  const ShowPhase(this.label);

  final String label;
}

/// A hung sequence of works on one wall colour.
class Exhibition extends Entity {
  const Exhibition({
    required this.id,
    required this.title,
    required this.statement,
    required this.curatorId,
    required this.wall,
    required this.artworkIds,
    required this.opensAt,
    required this.closesAt,
  });

  @override
  final String id;
  final String title;
  final String statement;
  final String curatorId;
  final int wall;

  /// Hanging order, entrance first.
  final List<String> artworkIds;
  final DateTime opensAt;

  /// First moment the show is no longer open.
  final DateTime closesAt;

  static const minimumWorks = 3;
  static const maximumWorks = 12;

  ShowPhase phaseAt(DateTime now) => opensAt.isAfter(now)
      ? ShowPhase.upcoming
      : closesAt.isAfter(now)
      ? ShowPhase.open
      : ShowPhase.closed;

  @override
  List<Object?> get props => [
    id,
    title,
    statement,
    curatorId,
    wall,
    artworkIds,
    opensAt,
    closesAt,
  ];
}

/// Why an exhibition cannot be saved, or null.
String? exhibitionProblem({
  required List<String> artworkIds,
  required DateTime opensAt,
  required DateTime closesAt,
}) => artworkIds.length < Exhibition.minimumWorks
    ? 'Hang at least ${Exhibition.minimumWorks} works'
    : artworkIds.length > Exhibition.maximumWorks
    ? 'A wall holds ${Exhibition.maximumWorks} works at most'
    : !closesAt.isAfter(opensAt)
    ? 'The show must close after it opens'
    : null;

/// Weekly brief with rules an entry has to meet.
class Challenge extends Entity {
  const Challenge({
    required this.id,
    required this.title,
    required this.brief,
    required this.endsAt,
    this.styles = const {},
    this.hueFrom,
    this.hueTo,
    this.minimumContrast = 0,
    this.maximumDensity = 1,
  });

  @override
  final String id;
  final String title;
  final String brief;
  final DateTime endsAt;

  /// Allowed styles; empty allows all.
  final Set<ArtStyle> styles;

  /// Allowed hues going clockwise from [hueFrom] to [hueTo]; may pass 360.
  final double? hueFrom;
  final double? hueTo;
  final double minimumContrast;
  final double maximumDensity;

  bool isOpen(DateTime now) => endsAt.isAfter(now);

  /// Rules in plain words.
  List<String> get rules => [
    if (styles.isNotEmpty) '${styles.map((s) => s.label).join(' or ')} only',
    if (hueFrom != null)
      'Hue between ${hueFrom!.round()} and ${hueTo!.round()} degrees, no fixed '
          'palette',
    if (minimumContrast > 0)
      'Contrast of at least ${(minimumContrast * 100).round()}',
    if (maximumDensity < 1)
      'Density of at most ${(maximumDensity * 100).round()}',
  ];

  /// First broken rule, or null when [recipe] qualifies.
  String? problem(ArtRecipe recipe) {
    if (styles.isNotEmpty && !styles.contains(recipe.style)) {
      return 'Use ${styles.map((s) => s.label).join(' or ')}';
    }
    final from = hueFrom;
    if (from != null) {
      if (recipe.inks.isNotEmpty) return 'Switch the fixed palette off';
      final width = (hueTo! - from) % 360;
      if ((recipe.hue - from) % 360 > width) {
        return 'Move the hue between ${from.round()} and ${hueTo!.round()}';
      }
    }
    if (recipe.contrast < minimumContrast) {
      return 'Raise the contrast to ${(minimumContrast * 100).round()}';
    }
    if (recipe.density > maximumDensity) {
      return 'Lower the density to ${(maximumDensity * 100).round()}';
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    brief,
    endsAt,
    styles,
    hueFrom,
    hueTo,
    minimumContrast,
    maximumDensity,
  ];
}
