# ScanVault

Turn paper into clean pages you can find by any word.

## Features

**Scan**
- Camera flow with page detection, four draggable corners and true perspective correction
- Four looks per page: original, clean, grey, black and white
- Several pages per document, or type a page instead
- Title, kind, amount, dates and tags are read from the text and suggested

**Work with pages**
- Reorder, add, remove and rotate pages; apply one look to all
- Split a document at any page, or merge several into one
- Draw signatures once, then drag and resize them onto any page

**Find**
- Search inside every page with highlighted matches and ranking
- Filters for kind, tags, period and starred, with four orders and recent searches
- Nested folders with paths, colours and safe moves
- Tags that can be renamed, merged or removed everywhere at once

**Keep safe**
- Vault behind a PIN: locked papers vanish from home, folders and search
- Keypad pauses after five wrong attempts, and the vault closes by itself
- Bin with restore, a retention period you choose and automatic clean-up
- Undo after every delete, move and merge

**Stay ahead**
- Expiry dates for cards, warranties and contracts, with reminders
- Insights: documents by kind and receipt totals by month

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_home.png" alt="Home" width="200"><br><sub>Home</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_camera.png" alt="Camera" width="200"><br><sub>Camera</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_type_a_page.png" alt="Type a page" width="200"><br><sub>Type a page</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_adjust_corners.png" alt="Adjust corners" width="200"><br><sub>Adjust corners</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_choose_a_look.png" alt="Choose a look" width="200"><br><sub>Choose a look</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_save_scan.png" alt="Save scan" width="200"><br><sub>Save scan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_document.png" alt="Document" width="200"><br><sub>Document</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_edit_details.png" alt="Edit details" width="200"><br><sub>Edit details</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_adjust_page.png" alt="Adjust page" width="200"><br><sub>Adjust page</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_sign_page.png" alt="Sign page" width="200"><br><sub>Sign page</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_organise_pages.png" alt="Organise pages" width="200"><br><sub>Organise pages</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_folders.png" alt="Folders" width="200"><br><sub>Folders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_folder.png" alt="Folder" width="200"><br><sub>Folder</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_search_results.png" alt="Search results" width="200"><br><sub>Search results</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_vault.png" alt="Vault" width="200"><br><sub>Vault</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_reminders.png" alt="Reminders" width="200"><br><sub>Reminders</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_tags.png" alt="Tags" width="200"><br><sub>Tags</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_tag.png" alt="Tag" width="200"><br><sub>Tag</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_signatures.png" alt="Signatures" width="200"><br><sub>Signatures</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_new_signature.png" alt="New signature" width="200"><br><sub>New signature</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_bin.png" alt="Bin" width="200"><br><sub>Bin</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create one. The vault
asks you to choose a PIN the first time; two sample documents are inside.

## Architecture

```
lib/
  core/            REST client, mock server, session, theme, shared widgets
  domain/          geometry, documents, folder tree, text analysis, search, PIN lock
  data/            JSON mappers, repositories, demo camera, sample papers
  presentation/
    cubits/        preferences and vault lock
    pages/         one file per screen
    widgets/       paper painter, desk view, pickers
```

A page is stored as text plus edits (crop, look, rotation, signatures) and painted on
demand, so every edit can be changed later. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/folders` | `id, name, colorValue, parentId` |
| `/documents` | `id, title, folderId, kind, pages[], tags[], createdAt, amountCents, expiresOn, isStarred, isLocked, deletedAt` |
| `/documents` pages | `lines[], filter, quarterTurns, crop[8], stamps[]` |
| `/documents` stamps | `strokes[][], colorValue, x, y, width` |
| `/signatures` | `id, name, strokes[][], colorValue` |

To scan real paper, replace `data/demo_camera.dart` with a camera package and a text
recogniser that fill `DocPage`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the perspective maths, text analysis, search ranking, folder moves,
splitting and merging, tags, reminders and the PIN lock. The screenshot tour opens every
screen on a large and a small phone and fails on overflow.

## Limitations

- The camera is a demo: it photographs drawn sample sheets, not the real world.
- Text recognition is not included. Sample sheets carry their text with them.
- The PIN hides documents in the app. It does not encrypt them.
- Documents can be copied as text. PDF export is not included.
- Reminders appear in the app, not as push notifications.
