# GoalPot

Savings goals as jars you can watch fill up, with a straight answer to "will I make it in time?".

## Features

**Pots**
- A jar per goal with target, date, icon, colour and a reason
- Cost list that adds up to the target and can be ticked off as you buy
- Deposits with suggestions, withdrawals with a reason, both with undo
- Lock a pot: taking money out early asks first
- Move money between pots; removing one half of a move removes both
- Save together: contributions per person
- Milestones at every quarter, and a shelf for finished pots

**Plan**
- Timeline of finish lines with pace, projected date and delay
- Compares what all dates need with what you save on average and automatically
- What if: try a monthly amount, then move the date or automate it
- Share out money over all pots by need, equally or in order, exact to the cent and never past a target

**Autosave**
- Weekly, fortnightly or monthly deposits that catch up after missed days
- Savings ladders that raise the amount every time
- The last deposit only tops the pot up; a full pot pauses its rule
- Round-ups to 1, 5 or 10 with a multiplier
- One-tap buttons for treats you skipped

**Motivation and insight**
- Weekly streak, badges with progress, monthly target
- Savings per month, by pot and by source
- News: full pots, close dates, falling behind, milestones, booked autosaves
- Searchable activity with filters and CSV export

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_rules.png" alt="Onboarding rules" width="200"><br><sub>Onboarding rules</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_pots.png" alt="Pots" width="200"><br><sub>Pots</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_pot_detail.png" alt="Pot detail" width="200"><br><sub>Pot detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_deposit.png" alt="Deposit" width="200"><br><sub>Deposit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_full_pot.png" alt="Full pot" width="200"><br><sub>Full pot</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_what_if.png" alt="What if" width="200"><br><sub>What if</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_new_pot.png" alt="New pot" width="200"><br><sub>New pot</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_share_out.png" alt="Share out" width="200"><br><sub>Share out</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_finish_lines.png" alt="Finish lines" width="200"><br><sub>Finish lines</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_pot_order.png" alt="Pot order" width="200"><br><sub>Pot order</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_autosave.png" alt="Autosave" width="200"><br><sub>Autosave</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_round_up.png" alt="Round up" width="200"><br><sub>Round up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_new_rule.png" alt="New rule" width="200"><br><sub>New rule</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_badges.png" alt="Badges" width="200"><br><sub>Badges</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_news.png" alt="News" width="200"><br><sub>News</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_came_true.png" alt="Came true" width="200"><br><sub>Came true</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_pots_dark.png" alt="Pots dark" width="200"><br><sub>Pots dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you), or create your own.

## Architecture

```
lib/
  core/            REST client, mock server, session, theme, shared widgets
  domain/          goal progress, rules, sharing out, insights, alerts, money
  data/            REST repositories and JSON mapping, demo seed
  presentation/    preferences cubit, autosave runner, pages, widgets
```

Balances are derived from entries. `SaveRule.run` is a pure function that returns the deposits due and
the moved schedule; `AutosaveRunner` stores them when the app opens. Deposit ids contain the rule and
day, so nothing is booked twice. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/goals` | `id, name, icon, color, target, created, deadline, note, costs[{name, amount, paid}], members[], locked, priority, finishedOn?` |
| `/entries` | `id, goalId, amount (negative when taken out), date, source, note, by, moveId?` |
| `/rules` | `id, goalId, kind, amount, label, cadence, nextOn?, anchorDay, step, multiplier, paused` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. A production server should run
schedules itself instead of relying on the app being opened.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover pace and projections, milestones, catch-up of missed autosaves, ladders, round-ups,
sharing out to the cent, streaks and alerts. Flow tests deposit and undo, book due autosaves and
finish a full pot.

## Limitations

- GoalPot keeps count; it does not hold or move real money.
- Autosaves are booked when the app is opened, not in the background.
- Purchases for round-ups are typed in; no card is connected.
- People you save with are names only and have no access.
- News appears in the app; no push notifications are sent.
- The default backend is a mock server on the device.
