# PropertyPro

Find a home, check whether the price is fair, view it and negotiate, with a desk for the agency on the other side.

## Features

**Search**
- List or illustrated map with price pins; search by street, area or type
- Filters for price, type, area, rooms, size, amenities and reductions; five sort orders
- Saved searches that report new homes

**A home in detail**
- Street view and three rooms, floor plan, key figures and price history
- Price check against similar homes, full monthly cost with tax, insurance and fees
- Private notes, price-drop alerts and a three-way comparison with the best values marked

**Viewings and offers**
- Viewing times that avoid the agent's calendar and leave you an hour to travel; in person or by video
- Offers with deposit, date and conditions; counter-offers, a 72 hour deadline and a full negotiation log
- Accepting an offer puts the home under offer and declines the others

**Budget**
- The most you can afford from income, debts and savings, applied across the app
- Repayment plan by year, and what paying extra saves

**Agency desk** (switch the role in Settings)
- Offers and viewing requests to answer, slow listings, prices by area
- Create and edit listings, drafts, price and status changes with an audit trail

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_homes.png" alt="Homes" width="200"><br><sub>Homes</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_map.png" alt="Map" width="200"><br><sub>Map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_home_detail.png" alt="Home detail" width="200"><br><sub>Home detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_home_plan_and_price.png" alt="Home plan and price" width="200"><br><sub>Home plan and price</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_agent.png" alt="Agent" width="200"><br><sub>Agent</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_book_viewing.png" alt="Book viewing" width="200"><br><sub>Book viewing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_make_offer.png" alt="Make offer" width="200"><br><sub>Make offer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_saved.png" alt="Saved" width="200"><br><sub>Saved</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_compare.png" alt="Compare" width="200"><br><sub>Compare</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_viewings.png" alt="Viewings" width="200"><br><sub>Viewings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_viewing_feedback.png" alt="Viewing feedback" width="200"><br><sub>Viewing feedback</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_offer.png" alt="Offer" width="200"><br><sub>Offer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_budget.png" alt="Budget" width="200"><br><sub>Budget</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_repayment_plan.png" alt="Repayment plan" width="200"><br><sub>Repayment plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_agency_desk.png" alt="Agency desk" width="200"><br><sub>Agency desk</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_agency_listings.png" alt="Agency listings" width="200"><br><sub>Agency listings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_agency_edit_listing.png" alt="Agency edit listing" width="200"><br><sub>Agency edit listing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_agency_offers.png" alt="Agency offers" width="200"><br><sub>Agency offers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_agency_offer.png" alt="Agency offer" width="200"><br><sub>Agency offer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_homes_dark.png" alt="Homes dark" width="200"><br><sub>Homes dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_budget_dark.png" alt="Budget dark" width="200"><br><sub>Budget dark</sub></td></tr>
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
  domain/         listings, search, finance, market estimate, viewings, offers, notices
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets; market_scope.dart joins the collections
```

House pictures, floor plans and the map are drawn in code, so the app ships no photos. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Prices are whole dollars.

| Collection | Fields |
|---|---|
| `/properties` | id, title, area, type, beds, baths, sqft, year, description, features, agentId, prices[], monthlyFee, status, x, y, views, events[] |
| `/agents` | id, name, phone, bio, sales, since |
| `/saved` | id (property), savedAt, note |
| `/searches` | id, name, filter, checkedAt |
| `/viewings` | id, propertyId, agentId, at, visitor, isMine, isVideo, status, stars, feedback, events[] |
| `/offers` | id, propertyId, amount, depositPercent, closeDays, expiresAt, buyer, isMine, conditions, counter, message, status, events[] |

A real server should decide `isMine` from the session, check roles, and accept an offer in one transaction.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Homes, people and the city are fictional. The map is an illustration, not a real map.
- Offers are not legally binding and nothing is sent to an agency.
- The price check uses asking prices of other listings, not sales. It is not a valuation.
- Tax and insurance rates are fixed averages. New listings are placed near the middle of the map.
- Updates appear inside the app; there are no push notifications.
