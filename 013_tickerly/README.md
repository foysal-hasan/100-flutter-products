# Tickerly

A stock market simulator with real order types, live prices and an honest look at your own decisions.

## Features

**Market**
- Sixteen invented companies with a year of daily candles, dividends and key figures
- Prices that move every few seconds, an index and the movers of the day
- Line and candle charts from one week to one year; drag to read a day, dots mark your trades, optional 20-day average
- Screener by sector, price, profit, dividend and distance to the yearly low
- Side-by-side comparison of two stocks

**Trading**
- Market, limit and stop orders, valid today or until cancelled
- Open orders hold back cash and shares; stops are checked for cover again when they fire
- Order review with a warning when one position gets too large
- A note on every order: why did you make this trade?

**Portfolio**
- Account value over time, positions with average cost, allocation by sector
- Performance against the index, deepest fall, win rate and closed trades
- Dividends paid for shares held on the ex-date

**Stay informed**
- Several watchlists with drag to reorder
- Price alerts that announce themselves on any screen
- News filtered by your positions or watchlists
- Activity feed of fills, alerts and dividends

**Settings**
- Pause the market, skip order review, chart defaults, start over with $5,000 to $100,000

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_orders.png" alt="Onboarding orders" width="200"><br><sub>Onboarding orders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_markets.png" alt="Markets" width="200"><br><sub>Markets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_watchlist_editor.png" alt="Watchlist editor" width="200"><br><sub>Watchlist editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_screener.png" alt="Screener" width="200"><br><sub>Screener</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_stock.png" alt="Stock" width="200"><br><sub>Stock</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_stock_candles.png" alt="Stock candles" width="200"><br><sub>Stock candles</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_compare.png" alt="Compare" width="200"><br><sub>Compare</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_price_alert.png" alt="Price alert" width="200"><br><sub>Price alert</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_order_ticket.png" alt="Order ticket" width="200"><br><sub>Order ticket</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_order_review.png" alt="Order review" width="200"><br><sub>Order review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_order_filled.png" alt="Order filled" width="200"><br><sub>Order filled</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_portfolio.png" alt="Portfolio" width="200"><br><sub>Portfolio</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_performance.png" alt="Performance" width="200"><br><sub>Performance</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_order_history.png" alt="Order history" width="200"><br><sub>Order history</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_news.png" alt="News" width="200"><br><sub>News</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_story.png" alt="Story" width="200"><br><sub>Story</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_markets_light.png" alt="Markets light" width="200"><br><sub>Markets light</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_stock_light.png" alt="Stock light" width="200"><br><sub>Stock light</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create your own.

## Architecture

```
lib/
  core/           REST client, mock server, session, theme, widgets, charts
  domain/         Stock, Order, Portfolio (replay), performance, screener,
                  alerts, watchlists, activity
  data/           JSON mappers and generated market data
  presentation/   cubits, pages, widgets, artwork
```

The portfolio is never stored. `Portfolio.replay` rebuilds cash, positions, results and dividends from the order history, which makes every figure traceable. `MarketCubit` owns live prices and `TradingCubit` executes waiting orders against them. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/stocks` | `id, name, sector, about, sharesOutstanding, earningsPerShare, candles [[date, open, high, low, close, volume]], dividends [{exDate, amount}]` |
| `/orders` | `id, symbol, side, type, status, shares, placedAt, triggerPrice, price, closedAt, expiresAt, note` |
| `/watchlists` | `id, name, symbols` |
| `/alerts` | `id, symbol, price, isAbove, createdAt, triggeredAt` |
| `/news` | `id, title, body, source, date, symbols` |

For live quotes, replace the timer in `MarketCubit` with your price stream.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- Companies, prices and news are invented, and all money is virtual. This is not investment advice.
- Prices follow a random walk and trade around the clock; there are no market hours, fees or splits.
- Limit orders, stops and alerts are only checked while the app is open.
- Only whole shares and long positions are supported.
