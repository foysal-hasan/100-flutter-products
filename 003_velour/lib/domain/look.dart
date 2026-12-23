import 'package:velour/core/core.dart';

import 'garment.dart';

enum Occasion {
  work('Work'),
  evening('Evening'),
  weekend('Weekend'),
  travel('Travel'),
  wedding('Wedding guest');

  const Occasion(this.label);

  final String label;
}

/// A piece in a chosen colour.
class LookPiece extends Equatable {
  const LookPiece({required this.garmentId, required this.colour});

  final String garmentId;
  final String colour;

  @override
  List<Object?> get props => [garmentId, colour];
}

/// An outfit made of at most one piece per slot.
class Look extends Entity {
  const Look({
    required this.id,
    required this.name,
    required this.occasion,
    required this.pieces,
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final Occasion occasion;
  final Map<LookSlot, LookPiece> pieces;
  final String note;

  @override
  List<Object?> get props => [id, name, occasion, pieces, note];
}

/// Puts [piece] into [slot]. A dress removes top and bottom, and the reverse.
Map<LookSlot, LookPiece> placePiece(
  Map<LookSlot, LookPiece> pieces,
  LookSlot slot,
  LookPiece piece,
) => {
  for (final entry in pieces.entries)
    if (!_excludes(slot, entry.key)) entry.key: entry.value,
  slot: piece,
};

bool _excludes(LookSlot placed, LookSlot other) =>
    placed == LookSlot.dress &&
        (other == LookSlot.top || other == LookSlot.bottom) ||
    other == LookSlot.dress &&
        (placed == LookSlot.top || placed == LookSlot.bottom);

/// What a look still needs before it can be worn out of the door.
String? missingFrom(Map<LookSlot, LookPiece> pieces) {
  if (!pieces.containsKey(LookSlot.dress)) {
    final hasTop = pieces.containsKey(LookSlot.top);
    final hasBottom = pieces.containsKey(LookSlot.bottom);
    if (!hasTop && !hasBottom) return 'Start with a dress or a top';
    if (!hasTop) return 'Add a top';
    if (!hasBottom) return 'Add a bottom';
  }
  return pieces.containsKey(LookSlot.shoes) ? null : 'Add shoes';
}

enum Harmony {
  tonal('Tonal', 'Neutrals only. Let the fabrics do the talking.'),
  accent('One accent', 'A single colour against neutrals. Hard to get wrong.'),
  balanced('Balanced', 'The colours sit next to or opposite each other.'),
  busy('Competing', 'Swap one colour for a neutral to calm it down.');

  const Harmony(this.label, this.advice);

  final String label;
  final String advice;
}

/// Judges colours the way a stylist would: neutrals always work, one accent is
/// safe, two should be neighbours or opposites on the wheel.
Harmony harmonyOf(Iterable<int> colours) {
  final hues = <double>[];
  for (final value in colours) {
    final hsl = HSLColor.fromColor(Color(value));
    final isNeutral =
        hsl.saturation < 0.28 || hsl.lightness < 0.18 || hsl.lightness > 0.86;
    if (isNeutral) continue;
    if (hues.every((hue) => _distance(hue, hsl.hue) > 15)) hues.add(hsl.hue);
  }
  if (hues.isEmpty) return Harmony.tonal;
  if (hues.length == 1) return Harmony.accent;
  if (hues.length == 2) {
    final distance = _distance(hues.first, hues.last);
    if (distance <= 60 || distance >= 150) return Harmony.balanced;
  }
  return Harmony.busy;
}

double _distance(double a, double b) {
  final gap = (a - b).abs() % 360;
  return gap > 180 ? 360 - gap : gap;
}

/// A look chosen for one day. The id is the date as `yyyy-MM-dd`, so a day
/// holds one look.
class PlannedLook extends Entity {
  const PlannedLook({
    required this.id,
    required this.lookId,
    this.isWorn = false,
  });

  static String idFor(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

  @override
  final String id;
  final String lookId;
  final bool isWorn;

  DateTime get day => DateTime.parse(id);

  @override
  List<Object?> get props => [id, lookId, isWorn];
}
