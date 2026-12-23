# Satoshi View

A crypto portfolio tracker that knows where every coin is, what it cost and what the tax office will ask.

## Features

**Portfolio**
- Value ring with today's change, cost basis, open and realised results
- Value over 7 days to a year, rebuilt from your transactions
- Positions with average cost and every purchase lot
- Hide all values with one tap

**Records**
- Buy, sell, reward, spend and transfer, with trading and network fees
- Wallets for exchanges, phones and cold storage, with the share in your own custody
- The ledger refuses entries, edits and deletions that would spend coins you did not have
- CSV import with a preview and a reason for every row it skips
- Search and filters by type and wallet

**Planning**
- Savings plans with reminders, one-tap recording, pause and skip
- "What if I had saved?" tests a plan on the last year and compares it with buying at once
- Target shares with drift bars and concrete trades to rebalance

**Taxes**
- Gains per year, split at one year of holding, plus income from rewards
- First in first out, last in first out or highest cost first
- CSV of all disposals

**Market**
- Twelve coins with favourites, categories, sorting and a market mood gauge
- Alerts above or below a price, or on a sharp daily move
- Converter between coins and currencies
- Values in dollars, euros, pounds or bitcoin

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_plans.png" alt="Onboarding plans" width="200"><br><sub>Onboarding plans</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_portfolio.png" alt="Portfolio" width="200"><br><sub>Portfolio</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_portfolio_coins.png" alt="Portfolio coins" width="200"><br><sub>Portfolio coins</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_coin.png" alt="Coin" width="200"><br><sub>Coin</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_position.png" alt="Position" width="200"><br><sub>Position</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_alert_form.png" alt="Alert form" width="200"><br><sub>Alert form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_market.png" alt="Market" width="200"><br><sub>Market</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_transaction.png" alt="Transaction" width="200"><br><sub>Transaction</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_new_transaction.png" alt="New transaction" width="200"><br><sub>New transaction</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_import.png" alt="Import" width="200"><br><sub>Import</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_wallets.png" alt="Wallets" width="200"><br><sub>Wallets</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_wallet.png" alt="Wallet" width="200"><br><sub>Wallet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_plan_form.png" alt="Plan form" width="200"><br><sub>Plan form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_simulator.png" alt="Simulator" width="200"><br><sub>Simulator</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_rebalance.png" alt="Rebalance" width="200"><br><sub>Rebalance</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_targets.png" alt="Targets" width="200"><br><sub>Targets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_tax_report.png" alt="Tax report" width="200"><br><sub>Tax report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_converter.png" alt="Converter" width="200"><br><sub>Converter</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_portfolio_dark.png" alt="Portfolio dark" width="200"><br><sub>Portfolio dark</sub></td></tr>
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
  domain/         Ledger (lots, disposals), tax report, savings plans,
                  rebalancing, alerts, CSV import, currencies
  data/           JSON mappers and generated price history
  presentation/   cubits, pages, widgets, artwork
```

Balances are never stored. `Ledger.replay` derives positions, wallet balances, lots and gains from the transactions, so changing the cost method recalculates everything. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/coins` | `id, name, color, category, about, supply, maxSupply, closes` (daily USD closes, oldest first, today last) |
| `/transactions` | `id, type, coinId, walletId, toWalletId, amount, price, date, fee, networkFee, note, planId` |
| `/wallets` | `id, name, kind` |
| `/plans` | `id, coinId, walletId, amount, frequency, start, nextDate, isPaused` |
| `/targets` | `id` (coin symbol)`, percent` |
| `/alerts` | `id, coinId, kind, target, isEnabled, triggeredAt` |

Prices and fees are in USD. For live quotes, replace the timer in `PriceFeedCubit` with your price stream.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- Prices and history are simulated, also for Bitcoin and Ethereum. The other coins are invented.
- The app records transactions; it cannot buy, sell or move coins and never asks for keys.
- Lots are pooled across wallets. Some countries require separate pools.
- Exchange rates of currencies are fixed.
- Alerts and plan reminders appear inside the app; there are no push notifications.
- The tax report is an overview and not tax advice.
