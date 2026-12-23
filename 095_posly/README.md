# POSly

A point of sale for cafés and small shops: fast register, honest cash drawer, and numbers you can act on.

## Features

**Sell**
- Touch register with categories, search, custom amounts, options (size, milk, extras) and kitchen notes
- Tickets with discount, tax and customer; park a table and continue later
- Cash with change, card with tip, voucher, or any split of them
- Receipt with shop name and footer, copied as text
- Tablets show the ticket beside the menu

**After the sale**
- Sales history with search and filters
- Full or partial refunds with the exact share of discount and tax, optional restock
- Loyalty points, rewards, purchase history and notes per customer

**Run the shop**
- Items with options, tracked stock, sold-out handling and quick restock
- Cash drawer shifts: float, cash in and out, blind count, difference
- Roles: cashiers give up to 10% discount; managers refund, change items, prices and tax
- Alerts for low stock, forgotten tickets, long shifts and drawer differences; audit trail

**Learn**
- Today, 7 and 30 days compared with the period before
- Best sellers, categories, payments, team, tax, tips, CSV export

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_register.png" alt="Register" width="200"><br><sub>Register</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_item_options.png" alt="Item options" width="200"><br><sub>Item options</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_ticket.png" alt="Ticket" width="200"><br><sub>Ticket</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_payment.png" alt="Payment" width="200"><br><sub>Payment</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_split_payment.png" alt="Split payment" width="200"><br><sub>Split payment</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_receipt.png" alt="Receipt" width="200"><br><sub>Receipt</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_open_tickets.png" alt="Open tickets" width="200"><br><sub>Open tickets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_sales.png" alt="Sales" width="200"><br><sub>Sales</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_refund.png" alt="Refund" width="200"><br><sub>Refund</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_cash_drawer.png" alt="Cash drawer" width="200"><br><sub>Cash drawer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_count_drawer.png" alt="Count drawer" width="200"><br><sub>Count drawer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_shift_report.png" alt="Shift report" width="200"><br><sub>Shift report</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_items.png" alt="Items" width="200"><br><sub>Items</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_edit_item.png" alt="Edit item" width="200"><br><sub>Edit item</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_options.png" alt="Options" width="200"><br><sub>Options</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_option_group_form.png" alt="Option group form" width="200"><br><sub>Option group form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_customers.png" alt="Customers" width="200"><br><sub>Customers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_customer.png" alt="Customer" width="200"><br><sub>Customer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_customer_form.png" alt="Customer form" width="200"><br><sub>Customer form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_register_dark.png" alt="Register dark" width="200"><br><sub>Register dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Change the role in Settings under "Working as".

## Architecture

```
lib/
  core/           REST client, mock backend, account, theme, widgets
  domain/         items, ticket maths, payments, refunds, shifts, loyalty, reports
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (ticket, preferences, ShopDesk use cases), pages, widgets
```

All money is stored in whole cents. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/items` | id, name, category, priceCents, groupIds[], stock (null when not counted), isActive |
| `/option_groups` | id, name, isSingle, options[name, priceCents] |
| `/sales` | id, number, date, staff, shiftId, ticket, payments[method, cents, tenderedCents, tipCents], refunds[units{}, cents, method, reason, staff, at] |
| `/open_tickets` | id, openedAt, staff, ticket |
| `/shifts` | id, openedAt, openedBy, floatCents, movements[cents, reason, staff, at], closedAt, closedBy, countedCents, note |
| `/customers` | id, name, phone, points, note |
| `/audit` | id, area, actor, summary, at |

`ticket` is `{lines[itemId, name, priceCents, quantity, note, options[]], discountPercent, taxPercent, customerId, hasReward, name}`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Card and voucher payments are simulated and always approved. A real terminal SDK has to be added.
- Receipts are shown and copied, not printed. There is no fiscal signature.
- The role is a local setting; a server must enforce it. Sale numbers are only unique on one device.
- One tax rate per ticket. Changing the currency changes the symbol, not the amounts.
