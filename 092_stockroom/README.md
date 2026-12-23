# StockRoom

Inventory for small warehouses: what is on each shelf, what runs low, what is on its way, and who moved it.

## Features

**Stock**
- Items by bin across warehouses, counters and vans, with search, category, level and location filters
- Item page with fill level, days of cover, 30-day history, average cost, margin and supplier
- Shelf labels with a scannable Code 39 barcode
- Stock in, stock out and transfers, limited to what the location holds

**Purchasing**
- Reorder suggestions from real sales, supplier lead time, open orders and pack size
- Purchase orders from draft to placed, partly received and received
- Deliveries update stock and the moving average cost
- Suppliers with minimum order, lead time, items and order history

**Control**
- Stock counts by location and category, optional blind counting, manager review before posting
- Ledger that is never edited: mistakes are reversed with a counter entry
- Roles: clerk, manager, auditor. Audit trail of every order, count and item change
- Alerts for low stock, late deliveries and counts to review

**Reports**
- Valuation by category, retail value and margin
- Units in and out, ABC analysis, dead stock, CSV export

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_overview.png" alt="Overview" width="200"><br><sub>Overview</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_stock.png" alt="Stock" width="200"><br><sub>Stock</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_stock_filters.png" alt="Stock filters" width="200"><br><sub>Stock filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_item.png" alt="Item" width="200"><br><sub>Item</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_shelf_label.png" alt="Shelf label" width="200"><br><sub>Shelf label</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_edit_item.png" alt="Edit item" width="200"><br><sub>Edit item</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_transfer.png" alt="Transfer" width="200"><br><sub>Transfer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_order.png" alt="Order" width="200"><br><sub>Order</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_receive_goods.png" alt="Receive goods" width="200"><br><sub>Receive goods</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_reorder.png" alt="Reorder" width="200"><br><sub>Reorder</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_new_order.png" alt="New order" width="200"><br><sub>New order</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_supplier.png" alt="Supplier" width="200"><br><sub>Supplier</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_supplier_form.png" alt="Supplier form" width="200"><br><sub>Supplier form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_counts.png" alt="Counts" width="200"><br><sub>Counts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_count_in_progress.png" alt="Count in progress" width="200"><br><sub>Count in progress</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_count_review.png" alt="Count review" width="200"><br><sub>Count review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_movements.png" alt="Movements" width="200"><br><sub>Movements</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_movement.png" alt="Movement" width="200"><br><sub>Movement</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_location.png" alt="Location" width="200"><br><sub>Location</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_locations.png" alt="Locations" width="200"><br><sub>Locations</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_overview_dark.png" alt="Overview dark" width="200"><br><sub>Overview dark</sub></td></tr>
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
  domain/         products, ledger, orders, counts, reorder, reports, barcode
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (preferences, StockDesk use cases), pages, widgets
```

`StockDesk` keeps products, ledger, orders and counts consistent. See
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/products` | id, name, sku, category, bin, stock{locationId: units}, reorderLevel, cost, price, supplierId, packSize |
| `/locations` | id, name, kind |
| `/movements` | id, productId, productName, type, quantity, reason, date, locationId, toLocationId, actor, reference, reverses |
| `/suppliers` | id, name, contact, email, phone, leadDays, minimumOrder |
| `/orders` | id, number, supplierId, locationId, status, createdAt, expected, lines[productId, name, ordered, received, unitCost] |
| `/counts` | id, number, locationId, status, startedAt, countedBy, lines[productId, name, bin, expected, counted] |
| `/audit` | id, area, actor, summary, at |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- The backend is simulated on the device. A real one should apply movements in a transaction.
- The role is a local setting; permissions must also be enforced by the server.
- Barcodes are drawn, not scanned: the app does not use the camera.
- Placing an order records it; nothing is sent to the supplier.
- Changing the currency changes the symbol, not the amounts.
