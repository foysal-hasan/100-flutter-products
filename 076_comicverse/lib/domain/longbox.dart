import 'package:comicverse/core/core.dart';

import 'comic.dart';

/// Collector grades with the share of a near-mint price each one fetches.
enum Grade {
  mint(9.8, 'NM/M', 2.4),
  nearMint(9.4, 'NM', 1),
  veryFine(8, 'VF', 0.7),
  fine(6, 'FN', 0.45),
  veryGood(4, 'VG', 0.28),
  good(2, 'GD', 0.15);

  const Grade(this.score, this.code, this.factor);

  final double score;
  final String code;
  final double factor;

  String get label => '$code $score';
}

/// A physical comic the user owns. The same issue can be owned twice.
class Copy extends Entity {
  const Copy({
    required this.id,
    required this.ref,
    required this.grade,
    required this.paidCents,
    required this.acquired,
    this.boxId,
    this.variant = 'Standard',
    this.isSigned = false,
    this.notes = '',
  });

  @override
  final String id;
  final IssueRef ref;
  final Grade grade;
  final int paidCents;
  final DateTime acquired;

  /// Storage box, or null when unfiled.
  final String? boxId;
  final String variant;
  final bool isSigned;
  final String notes;

  static const variants = ['Standard', 'Variant', 'Foil', 'Newsstand'];

  Copy fileIn(String? boxId) => Copy(
    id: id,
    ref: ref,
    grade: grade,
    paidCents: paidCents,
    acquired: acquired,
    boxId: boxId,
    variant: variant,
    isSigned: isSigned,
    notes: notes,
  );

  @override
  List<Object?> get props => [
    id,
    ref,
    grade,
    paidCents,
    acquired,
    boxId,
    variant,
    isSigned,
    notes,
  ];
}

class StorageBox extends Entity {
  const StorageBox({
    required this.id,
    required this.name,
    required this.location,
    required this.capacity,
  });

  @override
  final String id;
  final String name;
  final String location;
  final int capacity;

  @override
  List<Object?> get props => [id, name, location, capacity];
}

/// Estimated market value of [ref] in [grade], in cents.
///
/// Starts from the cover price, adds a premium for age, first issues and key
/// issues, then applies the grade, variant and signature.
int guideValueCents(
  Series series,
  int issue,
  Grade grade, {
  String variant = 'Standard',
  bool isSigned = false,
}) {
  final age = (series.issueCount - issue).clamp(0, 60) * 0.03;
  final rarity = series.keyIssues.containsKey(issue)
      ? 6.0
      : issue == 1
      ? 4.0
      : 1.0;
  final edition = switch (variant) {
    'Foil' => 1.8,
    'Variant' => 1.4,
    'Newsstand' => 1.2,
    _ => 1.0,
  };
  return (series.priceCents *
          (1 + age) *
          rarity *
          grade.factor *
          edition *
          (isSigned ? 1.5 : 1))
      .round();
}
