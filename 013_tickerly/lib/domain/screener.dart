import 'package:equatable/equatable.dart';

import 'market.dart';

enum ScreenerSort {
  gainers('Top gainers'),
  losers('Top losers'),
  marketCap('Largest'),
  dividend('Dividend yield'),
  name('A to Z');

  const ScreenerSort(this.label);

  final String label;
}

/// Finds stocks by text, sector, price and fundamentals.
class Screener extends Equatable {
  const Screener({
    this.query = '',
    this.sectors = const {},
    this.maxPrice,
    this.onlyProfitable = false,
    this.onlyDividends = false,
    this.nearLow = false,
    this.sort = ScreenerSort.gainers,
  });

  final String query;
  final Set<String> sectors;
  final double? maxPrice;
  final bool onlyProfitable;
  final bool onlyDividends;

  /// Within ten percent of the lowest price in a year.
  final bool nearLow;
  final ScreenerSort sort;

  int get activeCount => [
    sectors.isNotEmpty,
    maxPrice != null,
    onlyProfitable,
    onlyDividends,
    nearLow,
  ].where((active) => active).length;

  List<Stock> apply(Iterable<Stock> stocks) {
    final text = query.trim().toLowerCase();
    return stocks
        .where(
          (s) =>
              '${s.id} ${s.name} ${s.sector}'.toLowerCase().contains(text) &&
              (sectors.isEmpty || sectors.contains(s.sector)) &&
              (maxPrice == null || s.price <= maxPrice!) &&
              (!onlyProfitable || s.peRatio != null) &&
              (!onlyDividends || s.dividendYield > 0) &&
              (!nearLow || s.price <= s.yearLow * 1.1),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          ScreenerSort.gainers => b.dayChange.compareTo(a.dayChange),
          ScreenerSort.losers => a.dayChange.compareTo(b.dayChange),
          ScreenerSort.marketCap => b.marketCap.compareTo(a.marketCap),
          ScreenerSort.dividend => b.dividendYield.compareTo(a.dividendYield),
          ScreenerSort.name => a.name.compareTo(b.name),
        },
      );
  }

  Screener withQuery(String query) => Screener(
    query: query,
    sectors: sectors,
    maxPrice: maxPrice,
    onlyProfitable: onlyProfitable,
    onlyDividends: onlyDividends,
    nearLow: nearLow,
    sort: sort,
  );

  @override
  List<Object?> get props => [
    query,
    sectors,
    maxPrice,
    onlyProfitable,
    onlyDividends,
    nearLow,
    sort,
  ];
}
