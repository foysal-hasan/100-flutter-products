import 'package:equatable/equatable.dart';

import 'catalog.dart';
import 'units.dart';

/// A typed request such as "5 ft 11 in to cm".
class UnitQuery extends Equatable {
  const UnitQuery({
    required this.category,
    required this.value,
    required this.from,
    required this.source,
    this.to,
  });

  final UnitCategory category;

  /// In [from], with all parts combined.
  final double value;

  /// The first unit mentioned.
  final Unit from;

  /// The amount as typed, for example `5 ft 11 in`.
  final String source;

  /// Null when no target was named.
  final Unit? to;

  @override
  List<Object?> get props => [category, value, from, source, to];
}

final _part = RegExp(
  r'''(-?\d[\d,]*(?:\.\d+)?(?:\s+\d+/\d+)?|\d+/\d+|-?\.\d+)\s*([^\d\s,][^\d,]*?|"|')(?=\s*[,\d.]|\s*$)''',
);

/// Reads "1 1/2", "3/4", "1,200" and "2.5".
double? parseAmount(String text) {
  var total = 0.0;
  var isFirst = true;
  for (final word in text.replaceAll(',', '').trim().split(RegExp(r'\s+'))) {
    final fraction = RegExp(r'^(\d+)/(\d+)$').firstMatch(word);
    final value = fraction == null
        ? double.tryParse(word)
        : int.parse(fraction[2]!) == 0
        ? null
        : int.parse(fraction[1]!) / int.parse(fraction[2]!);
    if (value == null || !value.isFinite || (!isFirst && fraction == null)) {
      return null;
    }
    total += value;
    isFirst = false;
  }
  return total;
}

/// Understands `amount unit [amount unit ...] [to|in|as unit]`. Returns null
/// when the text is not a conversion.
UnitQuery? parseQuery(String text, Catalog catalog) {
  // Digits inside a unit would read as a new amount.
  final source = text
      .trim()
      .replaceAll(RegExp('l/100 ?km', caseSensitive: false), 'lphk')
      .replaceAll(RegExp(r'(?<=[a-zA-Z])2(?![\d.])'), '²')
      .replaceAll(RegExp(r'(?<=[a-zA-Z])3(?![\d.])'), '³');
  if (!source.contains(RegExp(r'\d'))) return null;
  // "in" is both a preposition and inches, so the last separator that gives a
  // sensible reading wins: "11 in in cm" and "11 in to cm" both work.
  final separators = RegExp(
    r'(?<=\s)(to|into|in|as|=)(?=\s)',
  ).allMatches(source);
  for (final match in separators.toList().reversed) {
    final target = catalog.lookup(source.substring(match.end));
    if (target.isEmpty) continue;
    final query = _read(source.substring(0, match.start), catalog, target);
    if (query != null) return query;
  }
  return _read(source, catalog, const []);
}

UnitQuery? _read(
  String source,
  Catalog catalog,
  List<(UnitCategory, Unit)> targets,
) {
  final text = source.trim();
  final parts = _part.allMatches(text).toList();
  if (parts.isEmpty ||
      parts.first.start != 0 ||
      parts.last.end != text.length) {
    return null;
  }
  final wanted = {for (final (category, _) in targets) category};
  for (final (category, first) in catalog.lookup(parts.first[2]!)) {
    if (targets.isNotEmpty && !wanted.contains(category)) continue;
    if (parts.length > 1 && (first.offset != 0 || first.isInverse)) continue;
    var base = 0.0;
    var isValid = true;
    for (final part in parts) {
      final unit = catalog
          .lookup(part[2]!)
          .where((m) => m.$1 == category)
          .firstOrNull
          ?.$2;
      final amount = parseAmount(part[1]!);
      if (unit == null || amount == null) {
        isValid = false;
        break;
      }
      base += unit.toBase(amount);
    }
    if (!isValid) continue;
    return UnitQuery(
      category: category,
      value: first.fromBase(base),
      from: first,
      source: text.replaceAll('lphk', 'L/100km'),
      to: targets.where((t) => t.$1 == category).firstOrNull?.$2,
    );
  }
  return null;
}
