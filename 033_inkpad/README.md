# Inkpad

Notes on coloured paper that link to each other, remind you and remember their past.

## Features

**Writing**
- Light Markdown with a formatting toolbar: headings, checklists, lists, quotes, bold, italic
- Markup is styled while you type; lists and checklists continue on the next line
- Undo and redo, live word count, automatic saving on close and in the background
- Reading view where checklists can be ticked and links can be followed

**Connecting**
- `[[Links]]` between notes with a picker, backlinks, and links that follow when a note is renamed
- Notebooks with covers, labels that can be renamed, merged and removed, seven paper colours
- Templates with `{date}` and `{weekday}`, editable, or made from any note

**Finding**
- Search over notes, archive and journal with highlighted excerpts, recent searches and combined filters
- Grid or list, three sort orders, pinned notes, multi-select for bulk actions

**Remembering**
- Reminders with repeat and snooze, grouped by urgency, with a badge when they are due
- Version history per writing session with word changes, preview and reversible restore
- Journal with a daily prompt, streaks and a calendar that shows how much you wrote

**Safety**
- Archive, and a trash that empties itself after 7, 30 or 90 days
- Undo for deleting, moving, relabelling and restoring; copy any note as Markdown

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_notes.png" alt="Notes" width="200"><br><sub>Notes</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_selection.png" alt="Selection" width="200"><br><sub>Selection</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_note.png" alt="Note" width="200"><br><sub>Note</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_editor.png" alt="Editor" width="200"><br><sub>Editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_link_a_note.png" alt="Link a note" width="200"><br><sub>Link a note</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_reminder.png" alt="Reminder" width="200"><br><sub>Reminder</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_labels_sheet.png" alt="Labels sheet" width="200"><br><sub>Labels sheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_version_history.png" alt="Version history" width="200"><br><sub>Version history</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_version.png" alt="Version" width="200"><br><sub>Version</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_search_suggestions.png" alt="Search suggestions" width="200"><br><sub>Search suggestions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_notebook.png" alt="Notebook" width="200"><br><sub>Notebook</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_manage_labels.png" alt="Manage labels" width="200"><br><sub>Manage labels</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_templates.png" alt="Templates" width="200"><br><sub>Templates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_edit_template.png" alt="Edit template" width="200"><br><sub>Edit template</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_trash.png" alt="Trash" width="200"><br><sub>Trash</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_reminders.png" alt="Reminders" width="200"><br><sub>Reminders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_notes_dark.png" alt="Notes dark" width="200"><br><sub>Notes dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you).

## Architecture

```
lib/
  domain/        note, markup (parser, links), text_editing, note_query, journal
  data/          JSON mappers and the demo seed
  presentation/  cubits, pages (one file per screen), shared widgets
  core/          REST client, mock server, account, theme, charts
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/notes` | `id, title, body, color, labels[], notebookId?, pinned, status, reminder?{at, repeat}, journalDay?, createdAt, updatedAt, trashedAt?, versions[]{at, title, body}` |
| `/notebooks` | `id, name, color, description` |
| `/templates` | `id, name, body, color` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Sign-in uses `/auth/*`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the markup parser, list continuation, links and renames, versions, trash expiry, queries, reminders and journal streaks. Flow tests rename a linked note, undo a deletion and write a journal entry. The screenshot tour opens every screen on two phone sizes.

## Limitations

- The default backend is simulated on the device; nothing is synchronised.
- Reminders appear inside the app. System notifications are not wired up.
- Notes are stored unencrypted, like all app preferences on the device.
- No images, attachments, tables or drawing.
