# PetPals

Find a shelter pet that fits your home, then keep every tablet, vaccine and weigh-in on track.

## Features

**Adopt**
- Describe your home once. Every shelter pet gets a fit score with reasons, worries and deal-breakers
- Search, filters for species, size, energy, children and seniors, and four sort orders
- Favourites with a side-by-side comparison, and shelter profiles
- Applications filled from your profile, two open at a time
- Pick, move and attend a visit. Visits skip Mondays and can change until two hours before
- Bringing a pet home moves it into your family with a first care plan

**Care**
- Reminders grouped into overdue, today, this week and later. One tap files a record and plans the next date
- Postpone, edit or delete, always with undo
- Records with costs and notes, vaccines with a valid-until date
- Weight chart with target and trend, in kilograms or pounds
- Expenses by month and kind, for one pet or everyone
- Pet passport with microchip, allergies, vet and vaccines, copied for a sitter

**Neighbourhood**
- Lost and found alerts with tips from neighbours and ready-made poster text
- Report a family pet missing from its care page and mark it as back home
- Mute, block and report neighbours, alerts and tips

**Inbox**
- Care reminders, shelter answers, missing pets within your radius, tips and birthdays

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_adopt.png" alt="Adopt" width="200"><br><sub>Adopt</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_pet.png" alt="Pet" width="200"><br><sub>Pet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_apply.png" alt="Apply" width="200"><br><sub>Apply</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_compare.png" alt="Compare" width="200"><br><sub>Compare</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_your_home.png" alt="Your home" width="200"><br><sub>Your home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_shelter.png" alt="Shelter" width="200"><br><sub>Shelter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_applications.png" alt="Applications" width="200"><br><sub>Applications</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_choose_visit.png" alt="Choose visit" width="200"><br><sub>Choose visit</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_welcome_home.png" alt="Welcome home" width="200"><br><sub>Welcome home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_my_pets.png" alt="My pets" width="200"><br><sub>My pets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_care_plan.png" alt="Care plan" width="200"><br><sub>Care plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_reminder.png" alt="Reminder" width="200"><br><sub>Reminder</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_records.png" alt="Records" width="200"><br><sub>Records</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_weight.png" alt="Weight" width="200"><br><sub>Weight</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_passport.png" alt="Passport" width="200"><br><sub>Passport</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_expenses.png" alt="Expenses" width="200"><br><sub>Expenses</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_edit_pet.png" alt="Edit pet" width="200"><br><sub>Edit pet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_nearby.png" alt="Nearby" width="200"><br><sub>Nearby</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_alert.png" alt="Alert" width="200"><br><sub>Alert</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_neighbour.png" alt="Neighbour" width="200"><br><sub>Neighbour</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_new_alert.png" alt="New alert" width="200"><br><sub>New alert</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_muted_and_blocked.png" alt="Muted and blocked" width="200"><br><sub>Muted and blocked</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_adopt_dark.png" alt="Adopt dark" width="200"><br><sub>Adopt dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you). It has two pets, a visit to schedule and an approved adoption.

## Architecture

```
lib/
  core/           REST client, mock server, session, theme, shared widgets
  domain/         pets, home match, applications, care, alerts, inbox
  data/           JSON mappers and seed records
  presentation/   settings cubit, shared actions, pages, widgets
```

`PetView` is a read-only snapshot of all collections for the signed-in user. Matching, scheduling and cost rules are plain functions in `domain/`. Pets are drawn by a painter from species and coat colour, so there are no image assets. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/pets` | id, name, species, breed, born, size, about, color, shelterId, energy, kids, dogs, cats, garden, maxHoursAlone, specialNeeds, fee, favourite, owned, since, chip, allergies, vet, targetWeight |
| `/shelters` | id, name, about, address, phone, distanceKm, hours |
| `/home` | id, type, garden, kids, dogs, cats, hoursAlone, activity, experienced, phone, complete |
| `/applications` | id, petId, applicant, phone, home, reason, sentAt, visitAt, closedAt, adopted |
| `/tasks` | id, petId, type, title, due, everyDays |
| `/records` | id, petId, type, title, date, cost, validUntil, note |
| `/weights` | id, petId, kilos, date |
| `/alerts` | id, authorId, lost, petId, species, color, title, details, place, distanceKm, at, resolvedAt |
| `/sightings` | id, alertId, authorId, text, place, at |
| `/members` | id, name, handle, bio, joinedAt |
| `/bonds` | id, memberId, kind (`mute`, `block`), since |
| `/reports` | id, target, targetId, reason, note, createdAt |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Shelters are simulated: an application is answered after 24 hours and every visit ends in an approval.
- Distances are fixed values. The app does not use your location or a map.
- Pets are illustrated; photo uploads are not included.
- Reminders appear in the inbox; there are no push notifications.
- The app is not veterinary advice.
