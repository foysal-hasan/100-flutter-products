import 'dart:math';

/// A card shows [value] as a numeral or as dots.
typedef PairCard = ({int value, bool isDots});

/// Memory game that matches numerals with amounts.
class PairsGame {
  PairsGame({required int pairs, required int max, required Random random})
    : cards = _deal(pairs, max, random);

  final List<PairCard> cards;
  final matched = <int>{};
  final open = <int>[];
  int misses = 0;

  static List<PairCard> _deal(int pairs, int max, Random random) {
    final values = [for (var i = 1; i <= max; i++) i]..shuffle(random);
    return [
      for (final v in values.take(pairs)) ...[
        (value: v, isDots: false),
        (value: v, isDots: true),
      ],
    ]..shuffle(random);
  }

  int get pairs => cards.length ~/ 2;
  bool get isDone => matched.length == pairs;
  bool isFaceUp(int i) => open.contains(i) || matched.contains(cards[i].value);

  /// Turns card [i]. Returns null when nothing happened or one card is open,
  /// else whether the two open cards match.
  bool? flip(int i) {
    if (open.length == 2 || isFaceUp(i)) return null;
    open.add(i);
    if (open.length < 2) return null;
    if (cards[open[0]].value == cards[open[1]].value) {
      matched.add(cards[i].value);
      open.clear();
      return true;
    }
    misses++;
    return false;
  }

  void closeMismatch() => open.clear();

  /// Pairs that count as found at the first try. Some misses are normal in a
  /// memory game, so only those beyond the number of pairs cost something.
  int get correct => max(0, pairs - max(0, misses - pairs));
}
