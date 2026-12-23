import 'package:tickerly/core/core.dart';

class Watchlist extends Entity {
  const Watchlist({
    required this.id,
    required this.name,
    this.symbols = const [],
  });

  @override
  final String id;
  final String name;
  final List<String> symbols;

  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist toggled(String symbol) => Watchlist(
    id: id,
    name: name,
    symbols: contains(symbol)
        ? symbols.where((s) => s != symbol).toList()
        : [...symbols, symbol],
  );

  Watchlist renamed(String name) =>
      Watchlist(id: id, name: name, symbols: symbols);

  /// Moves the symbol at [from] so that it ends up at [to].
  Watchlist moved(int from, int to) {
    final next = [...symbols];
    next.insert(to, next.removeAt(from));
    return Watchlist(id: id, name: name, symbols: next);
  }

  @override
  List<Object?> get props => [id, name, symbols];
}

/// Tells the user once when a stock crosses a price.
class PriceAlert extends Entity {
  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.price,
    required this.isAbove,
    required this.createdAt,
    this.triggeredAt,
  });

  /// The direction follows from where the price is now.
  factory PriceAlert.create({
    required String symbol,
    required double target,
    required double current,
    required DateTime now,
  }) => PriceAlert(
    id: newId(),
    symbol: symbol,
    price: target,
    isAbove: target > current,
    createdAt: now,
  );

  @override
  final String id;
  final String symbol;
  final double price;
  final bool isAbove;
  final DateTime createdAt;
  final DateTime? triggeredAt;

  bool get isActive => triggeredAt == null;

  bool isHit(double current) =>
      isActive && (isAbove ? current >= price : current <= price);

  PriceAlert triggered(DateTime at) => PriceAlert(
    id: id,
    symbol: symbol,
    price: price,
    isAbove: isAbove,
    createdAt: createdAt,
    triggeredAt: at,
  );

  @override
  List<Object?> get props => [
    id,
    symbol,
    price,
    isAbove,
    createdAt,
    triggeredAt,
  ];
}

class NewsStory extends Entity {
  const NewsStory({
    required this.id,
    required this.title,
    required this.body,
    required this.source,
    required this.date,
    this.symbols = const [],
  });

  @override
  final String id;
  final String title;
  final String body;
  final String source;
  final DateTime date;

  /// Companies the story is about.
  final List<String> symbols;

  int get readingMinutes => (body.split(' ').length / 200).ceil();

  @override
  List<Object?> get props => [id, title, body, source, date, symbols];
}
