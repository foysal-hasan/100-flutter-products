# Clinicly

Find a doctor, book the visit and keep everything that follows, for the whole family.

## Features

**Find**
- 14 doctors in six specialties and six clinics, sorted by soonest free time, rating or price
- Filters for availability, language, price, insurance, video visits and saved doctors
- Profiles with hours, reviews, coverage under your plan and your own past visits

**Book**
- Three visit lengths, at the clinic or by video, for any family member
- Free times from working hours, other bookings and your own calendar, so nothing overlaps
- Price split between insurance and patient before you confirm
- Move until four hours before; cancel free until 24 hours before, then half the price is billed
- Watch for an earlier time and move to it in two taps

**Visit**
- Online check-in from three days ahead with symptoms and medicines
- Clinic page with directions; join link for video visits

**Afterwards**
- Visit summaries, prescriptions, lab results and referrals with search and filters
- Referral to specialist search, question to the doctor, or follow-up booking from any record
- Bills with insurance share, due date and payment method
- One review per visit, which updates the doctor's average

**Account**
- Family members with insurance, allergies and conditions
- Updates for reminders, check-in, earlier times, bills, records and reviews
- Default patient, reminder lead time, light and dark themes

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_home.png" alt="Home" width="200"><br><sub>Home</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_find.png" alt="Find" width="200"><br><sub>Find</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filter.png" alt="Filter" width="200"><br><sub>Filter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_doctor.png" alt="Doctor" width="200"><br><sub>Doctor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_reviews.png" alt="Reviews" width="200"><br><sub>Reviews</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_clinic.png" alt="Clinic" width="200"><br><sub>Clinic</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_booked.png" alt="Booked" width="200"><br><sub>Booked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_visits.png" alt="Visits" width="200"><br><sub>Visits</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_visit_upcoming.png" alt="Visit upcoming" width="200"><br><sub>Visit upcoming</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_check_in.png" alt="Check in" width="200"><br><sub>Check in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_visit_past.png" alt="Visit past" width="200"><br><sub>Visit past</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_review.png" alt="Review" width="200"><br><sub>Review</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_records.png" alt="Records" width="200"><br><sub>Records</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_lab_result.png" alt="Lab result" width="200"><br><sub>Lab result</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_messages.png" alt="Messages" width="200"><br><sub>Messages</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_chat.png" alt="Chat" width="200"><br><sub>Chat</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_bills.png" alt="Bills" width="200"><br><sub>Bills</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_pay_bill.png" alt="Pay bill" width="200"><br><sub>Pay bill</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_family.png" alt="Family" width="200"><br><sub>Family</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_patient_details.png" alt="Patient details" width="200"><br><sub>Patient details</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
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
  core/           REST client, mock server, session, theme, shared widgets
  domain/         slot finder, visit windows, billing, search, notices
  data/           JSON mappers, clinic directory and patient history seeds
  presentation/   cubits, pages, widgets
```

`SlotFinder` is the only source of bookable times. Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/doctors` | id, name, specialty, clinicId, rating, reviewCount, years, fee, bio, hours[] (weekday, from, to), languages[], plans[], offersVideo, isSaved |
| `/clinics` | id, name, address, phone, access |
| `/busy` | id, doctorId, start, minutes |
| `/reviews` | id, doctorId, author, rating, text, at, appointmentId |
| `/patients` | id, name, relation, birthDate, plan, memberId, allergies, conditions |
| `/appointments` | id, doctorId, patientId, start, type, mode, reason, isCancelled, intake, wantsEarlier |
| `/bills` | id, appointmentId, title, total, covered, issuedAt, paidAt, method |
| `/records` | id, kind, title, patientId, doctorId, appointmentId, at, body, lines[] (label, value, note), referTo |
| `/messages` | id, doctorId, text, at, isMine, isRead |

A real server must check the slot again when an appointment is created or moved.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover overlapping slots, notice periods, cost split, cancellation fees, overdue bills, visit windows, search and notices.

## Limitations

- Doctors, clinics, insurers and patients are fictional.
- Payments only mark a bill as paid; no money moves.
- Video links are placeholders, and doctors do not answer messages in the demo.
- Bills for completed visits come from the seed data; only late cancellations create new ones.
- The clinic map is an illustration.
