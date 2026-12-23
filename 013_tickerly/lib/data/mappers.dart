import 'package:tickerly/core/core.dart';

import '../domain/market.dart';
import '../domain/order.dart';
import '../domain/watchlist.dart';

double _double(Object? value) => (value! as num).toDouble();
double? _doubleOrNull(Object? value) => (value as num?)?.toDouble();
DateTime _date(Object? value) => DateTime.parse(value! as String);
DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);
List<String> _strings(Object? value) =>
    ((value as List<dynamic>?) ?? const []).cast<String>();

/// Candles travel as `[date, open, high, low, close, volume]`.
Stock stockFromJson(Json json) => Stock(
  id: json['id'] as String,
  name: json['name'] as String,
  sector: json['sector'] as String,
  about: json['about'] as String,
  sharesOutstanding: _double(json['sharesOutstanding']),
  earningsPerShare: _double(json['earningsPerShare']),
  candles: [
    for (final c in (json['candles'] as List<dynamic>).cast<List<dynamic>>())
      Candle(
        date: _date(c[0]),
        open: _double(c[1]),
        high: _double(c[2]),
        low: _double(c[3]),
        close: _double(c[4]),
        volume: (c[5] as num).toInt(),
      ),
  ],
  dividends: [
    for (final d
        in (json['dividends'] as List<dynamic>? ?? const []).cast<Json>())
      Dividend(_date(d['exDate']), _double(d['amount'])),
  ],
);

Json stockToJson(Stock s) => {
  'id': s.id,
  'name': s.name,
  'sector': s.sector,
  'about': s.about,
  'sharesOutstanding': s.sharesOutstanding,
  'earningsPerShare': s.earningsPerShare,
  'candles': [
    for (final c in s.candles)
      [c.date.toIso8601String(), c.open, c.high, c.low, c.close, c.volume],
  ],
  'dividends': [
    for (final d in s.dividends)
      {'exDate': d.exDate.toIso8601String(), 'amount': d.amount},
  ],
};

Order orderFromJson(Json json) => Order(
  id: json['id'] as String,
  symbol: json['symbol'] as String,
  side: OrderSide.values.byName(json['side'] as String),
  type: OrderType.values.byName(json['type'] as String? ?? 'market'),
  status: OrderStatus.values.byName(json['status'] as String? ?? 'filled'),
  shares: (json['shares'] as num).toInt(),
  placedAt: _date(json['placedAt']),
  triggerPrice: _doubleOrNull(json['triggerPrice']),
  price: _doubleOrNull(json['price']),
  closedAt: _dateOrNull(json['closedAt']),
  expiresAt: _dateOrNull(json['expiresAt']),
  note: json['note'] as String? ?? '',
);

Json orderToJson(Order o) => {
  'id': o.id,
  'symbol': o.symbol,
  'side': o.side.name,
  'type': o.type.name,
  'status': o.status.name,
  'shares': o.shares,
  'placedAt': o.placedAt.toIso8601String(),
  'triggerPrice': o.triggerPrice,
  'price': o.price,
  'closedAt': o.closedAt?.toIso8601String(),
  'expiresAt': o.expiresAt?.toIso8601String(),
  'note': o.note,
};

Watchlist watchlistFromJson(Json json) => Watchlist(
  id: json['id'] as String,
  name: json['name'] as String,
  symbols: _strings(json['symbols']),
);

Json watchlistToJson(Watchlist w) => {
  'id': w.id,
  'name': w.name,
  'symbols': w.symbols,
};

PriceAlert alertFromJson(Json json) => PriceAlert(
  id: json['id'] as String,
  symbol: json['symbol'] as String,
  price: _double(json['price']),
  isAbove: json['isAbove'] as bool,
  createdAt: _date(json['createdAt']),
  triggeredAt: _dateOrNull(json['triggeredAt']),
);

Json alertToJson(PriceAlert a) => {
  'id': a.id,
  'symbol': a.symbol,
  'price': a.price,
  'isAbove': a.isAbove,
  'createdAt': a.createdAt.toIso8601String(),
  'triggeredAt': a.triggeredAt?.toIso8601String(),
};

NewsStory storyFromJson(Json json) => NewsStory(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  source: json['source'] as String,
  date: _date(json['date']),
  symbols: _strings(json['symbols']),
);

Json storyToJson(NewsStory s) => {
  'id': s.id,
  'title': s.title,
  'body': s.body,
  'source': s.source,
  'date': s.date.toIso8601String(),
  'symbols': s.symbols,
};
