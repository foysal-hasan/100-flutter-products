# Metricly

Shop analytics that says what changed, why, and whether you will reach the goal.

## Features

**Overview**
- Large trend with the earlier period, notes on the day they happened and exact values on touch
- Unusual days found against the same weekday of the last eight weeks
- Key figures you can reorder and hide, goals and pinned reports

**Explore**
- Eight metrics by range, channel, device and interval, compared with the previous period or a year earlier
- One line per channel, channel ranking, value table and CSV copy
- Each metric has its own page with a forecast, channel contributions and weekday pattern

**Customers and products**
- Five-step funnel with the biggest leak and what fixing it is worth
- Retention heatmap by first order month
- Products ranked by revenue, rise, fall or stock; days until sold out and view-to-order rate

**Workspace**
- Saved reports with notes, pinning, duplicates and editing
- Monthly and quarterly goals with projection and the pace still needed
- Alert rules with a preview of how often they would fire, and an inbox
- Dated notes and an audit trail

**Roles**: viewer, analyst and admin. Switch in Settings.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_overview.png" alt="Overview" width="200"><br><sub>Overview</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_overview_figures.png" alt="Overview figures" width="200"><br><sub>Overview figures</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_customise.png" alt="Customise" width="200"><br><sub>Customise</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_metric.png" alt="Metric" width="200"><br><sub>Metric</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_metric_drivers.png" alt="Metric drivers" width="200"><br><sub>Metric drivers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_save_report.png" alt="Save report" width="200"><br><sub>Save report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_funnel.png" alt="Funnel" width="200"><br><sub>Funnel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_retention.png" alt="Retention" width="200"><br><sub>Retention</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_products.png" alt="Products" width="200"><br><sub>Products</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_product.png" alt="Product" width="200"><br><sub>Product</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_workspace.png" alt="Workspace" width="200"><br><sub>Workspace</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_report.png" alt="Report" width="200"><br><sub>Report</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_goals.png" alt="Goals" width="200"><br><sub>Goals</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_goal_form.png" alt="Goal form" width="200"><br><sub>Goal form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_alert_form.png" alt="Alert form" width="200"><br><sub>Alert form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_notes.png" alt="Notes" width="200"><br><sub>Notes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_overview_dark.png" alt="Overview dark" width="200"><br><sub>Overview dark</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_retention_dark.png" alt="Retention dark" width="200"><br><sub>Retention dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         metrics, periods, insights, products, goals, alerts, reports, access
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets; board.dart joins results and settings
```

Ratios such as conversion are always recomputed from their parts, never averaged. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Money is whole cents, dates are `yyyy-MM-dd`.

| Collection | Fields |
|---|---|
| `/stats` | id, date, channel, device, visitors, productViews, carts, checkouts, orders, revenue, refunds, adSpend, newCustomers |
| `/products` | id, name, category, cents, stock, weeklyUnits[], weeklyViews[] |
| `/cohorts` | id, month, size, active[] |
| `/reports` | id, name, query{}, owner, note, pinned |
| `/annotations` | id, date, text, author |
| `/goals` | id, metric, target, span, channel |
| `/rules` | id, metric, condition, threshold, channel, isOn |
| `/audit` | id, at, actor, text |

The app loads all of `/stats` (about 3,200 rows for 13 months) and calculates on the device. For longer
history, aggregate on the server. A real server should also enforce roles and write the audit trail.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- All results are generated sample data for a fictional shop. No tracking script or shop is connected.
- Product, cohort and daily figures are generated separately and do not add up to each other exactly.
- Unique visitors are counted per day, so totals over longer periods count returning people again.
- Forecasts repeat the weekday average of four weeks; they know nothing about holidays or campaigns.
- Alerts are evaluated when the app is open and appear only inside it.
