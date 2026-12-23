# Salonly

Salon booking for guests, with a front desk mode for the team that runs the day.

## Features

**Booking**
- Menu with search, categories, sorting and saved services
- Extras that change the price and length of a visit
- Free times that respect shifts, lunch, days off, blocked time and other visits
- "Anyone" finds the artist with the most room; a waitlist covers full days

**Visits**
- Reschedule up to four hours before; cancel free until a day ahead, then half the price
- Receipts, aftercare advice, change history, reviews you can edit, one-tap rebooking

**Rewards and gifts**
- Points on every paid visit, three yearly tiers with higher earning, three rewards
- Gift cards to send, claim by code and spend across visits; credit returns on cancellation

**Front desk**
- Day calendar with a column per artist, live time line, check-in, payment with tip, no-shows
- Book for any guest, block an artist's time with conflict checks, keep allergy notes
- Edit the menu; follow revenue, chair use, no-show rate and best sellers

Switch between guest and front desk in Settings.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_home.png" alt="Home" width="200"><br><sub>Home</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_menu.png" alt="Menu" width="200"><br><sub>Menu</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_service.png" alt="Service" width="200"><br><sub>Service</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_choose_time.png" alt="Choose time" width="200"><br><sub>Choose time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_review_booking.png" alt="Review booking" width="200"><br><sub>Review booking</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_booked.png" alt="Booked" width="200"><br><sub>Booked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_artists.png" alt="Artists" width="200"><br><sub>Artists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_artist.png" alt="Artist" width="200"><br><sub>Artist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_visits.png" alt="Visits" width="200"><br><sub>Visits</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_visit.png" alt="Visit" width="200"><br><sub>Visit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_write_review.png" alt="Write review" width="200"><br><sub>Write review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_notices.png" alt="Notices" width="200"><br><sub>Notices</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_rewards.png" alt="Rewards" width="200"><br><sub>Rewards</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_gift_cards.png" alt="Gift cards" width="200"><br><sub>Gift cards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_gift_form.png" alt="Gift form" width="200"><br><sub>Gift form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_desk_day.png" alt="Desk day" width="200"><br><sub>Desk day</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_desk_new_visit.png" alt="Desk new visit" width="200"><br><sub>Desk new visit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_desk_checkout.png" alt="Desk checkout" width="200"><br><sub>Desk checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_desk_block_time.png" alt="Desk block time" width="200"><br><sub>Desk block time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_desk_guests.png" alt="Desk guests" width="200"><br><sub>Desk guests</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_desk_guest.png" alt="Desk guest" width="200"><br><sub>Desk guest</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_desk_menu.png" alt="Desk menu" width="200"><br><sub>Desk menu</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_desk_service_form.png" alt="Desk service form" width="200"><br><sub>Desk service form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_desk_insights.png" alt="Desk insights" width="200"><br><sub>Desk insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Try the gift code `MINT-7305`.

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         catalogue, visits and policy, free times, rewards, insights, notices
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets; salon.dart joins the collections
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Amounts are whole cents.

| Collection | Fields |
|---|---|
| `/services` | id, name, category, minutes, cents, description, aftercare, isActive, addOns[] |
| `/artists` | id, name, role, bio, categories, workdays, opens, closes, lunch, years |
| `/clients` | id, name, phone, note |
| `/visits` | id, clientId, serviceId, artistId, start, lines[], status, pointsSpent, rewardCents, giftCode, giftCents, tipCents, feeCents, pointsEarned, note, events[] |
| `/reviews` | id, artistId, clientId, visitId, serviceName, stars, text, at |
| `/blocks` | id, artistId, start, end, reason |
| `/waitlist` | id, serviceId, artistId, day |
| `/giftcards` | id (code), cents, to, from, message, boughtAt, isMine |

The signed-in guest is the client `me`. A real server must check roles, slot conflicts and gift card
balances itself.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- No payment is taken. The front desk records a payment made elsewhere, and gift cards are created without a charge.
- Reminders and waitlist messages appear inside the app; there are no push notifications.
- Guest and front desk share one device and one account in the demo.
- Times use the device's time zone.
