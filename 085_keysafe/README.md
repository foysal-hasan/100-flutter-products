# KeySafe

A password manager demo: strong passwords, one-time codes and a report that shows what to fix first.

> **Not for real passwords.** The vault and the PIN are stored unencrypted on the device. All bundled entries are
> invented. The PIN only hides the screen.

## Features

**Vault**
- Logins, cards, identities, Wi-Fi networks and secure notes, each with its own fields and validation
- Search that never matches secrets, filters by kind, folder and favourite, three sort orders
- Hidden values with show and copy; the clipboard is cleared after a chosen time
- Earlier passwords kept with dates; folders with colours; 30-day trash with undo and restore

**One-time codes**
- Standard six-digit codes (RFC 6238) from a setup key or `otpauth://` link, tested against the published vectors

**Generator**
- Passwords, passphrases and PINs from `Random.secure`, with entropy shown and session-only recent values

**Health**
- Score from 0 to 100 with easy to guess, weak, reused, old, unsafe-website and expiring items
- A page per problem with advice, and an ignore list

**Control**
- Activity log of views, copies and changes that stores names only
- CSV import with preview, duplicate detection and skipped rows; CSV export with a warning
- PIN lock with a delay, obvious PINs refused, and a wait after five wrong attempts that survives a restart

**Settings**: PIN, lock delay, clipboard time, password age limit, theme.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_vault.png" alt="Vault" width="200"><br><sub>Vault</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_login.png" alt="Login" width="200"><br><sub>Login</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_card.png" alt="Card" width="200"><br><sub>Card</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_add_item.png" alt="Add item" width="200"><br><sub>Add item</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_new_login.png" alt="New login" width="200"><br><sub>New login</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_codes.png" alt="Codes" width="200"><br><sub>Codes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_generator.png" alt="Generator" width="200"><br><sub>Generator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_passphrase.png" alt="Passphrase" width="200"><br><sub>Passphrase</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_health.png" alt="Health" width="200"><br><sub>Health</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_reused.png" alt="Reused" width="200"><br><sub>Reused</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_folders.png" alt="Folders" width="200"><br><sub>Folders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_trash.png" alt="Trash" width="200"><br><sub>Trash</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_import.png" alt="Import" width="200"><br><sub>Import</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_locked.png" alt="Locked" width="200"><br><sub>Locked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_vault_dark.png" alt="Vault dark" width="200"><br><sub>Vault dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`.

## Architecture

```
lib/
  app.dart          composition root: brand, providers, tabs
  domain/           items, health report, one-time codes, generator, CSV, activity events
  data/             JSON mappers and the mock seed
  presentation/
    cubits/         VaultController (changes and logging), lock, clipboard, settings
    pages/          one file per screen
    widgets/        field rows, code view, payment card, PIN pad
  core/             REST client, mock server, account, design system
```

Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/items` | id, title, kind, fields, updatedAt, passwordChangedAt, folderId, isFavourite, isIgnored, history[value, replacedAt], deletedAt |
| `/folders` | id, name, color |
| `/events` | id, at, action, title, itemId, detail |

Encrypt `fields` and `history` on the device before they are sent. A server should never see them in clear text.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- **No encryption at rest.** A production version needs a key derived from a master password and platform secure
  storage before it may hold real data.
- "Export my data" and the CSV export copy readable secrets to the clipboard.
- Strength is an estimate from length and character types plus a short list of common words. No breach database is
  checked.
- Filling passwords into other apps and biometric unlock are not included.
- The word list has 267 words, so passphrases start at seven words.
