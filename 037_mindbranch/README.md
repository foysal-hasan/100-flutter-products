# MindBranch

Mind maps that arrange themselves, turn ideas into tasks and read just as well as an outline.

## Features

**Canvas**
- Zoom, pan and drag ideas, with undo and redo across the canvas, outline and idea page
- Three automatic arrangements: compact columns, balanced and tree
- Fold branches, connect ideas across branches with dashed references, colour each idea
- Tap an idea for its toolbar, hold it to open its details

**Ideas**
- Notes, markers (key idea, risk, cost and more), tasks with due dates and links to other maps
- Move an idea under another one, with loops prevented
- Search ideas and notes across all maps, filtered by marker

**Outline and presentation**
- Edit the map as an indented list: indent, outdent, reorder, fold, check off
- Import and copy outlines as Markdown, including tasks, dates and notes
- Present a map slide by slide

**Starting points**
- Timed brainstorming that turns into a map
- Built-in templates with a live preview, plus your own maps as templates

**Library**
- Folders, favourites, sorting and search
- Tasks from every map grouped into overdue, today, upcoming and undated
- Named versions with previews and restore
- Map statistics: task progress, levels, words and branch sizes
- Trash with a configurable retention period

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_maps.png" alt="Maps" width="200"><br><sub>Maps</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_map_editor.png" alt="Map editor" width="200"><br><sub>Map editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_idea_selected.png" alt="Idea selected" width="200"><br><sub>Idea selected</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_balanced_map.png" alt="Balanced map" width="200"><br><sub>Balanced map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_arrange.png" alt="Arrange" width="200"><br><sub>Arrange</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_idea_details.png" alt="Idea details" width="200"><br><sub>Idea details</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_outline.png" alt="Outline" width="200"><br><sub>Outline</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_present.png" alt="Present" width="200"><br><sub>Present</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_map_details.png" alt="Map details" width="200"><br><sub>Map details</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_versions.png" alt="Versions" width="200"><br><sub>Versions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_tasks.png" alt="Tasks" width="200"><br><sub>Tasks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_ideas.png" alt="Ideas" width="200"><br><sub>Ideas</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_templates.png" alt="Templates" width="200"><br><sub>Templates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_template_preview.png" alt="Template preview" width="200"><br><sub>Template preview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_new_map.png" alt="New map" width="200"><br><sub>New map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_brainstorm.png" alt="Brainstorm" width="200"><br><sub>Brainstorm</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_import_outline.png" alt="Import outline" width="200"><br><sub>Import outline</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_folders.png" alt="Folders" width="200"><br><sub>Folders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_trash.png" alt="Trash" width="200"><br><sub>Trash</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_maps_dark.png" alt="Maps dark" width="200"><br><sub>Maps dark</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_map_editor_dark.png" alt="Map editor dark" width="200"><br><sub>Map editor dark</sub></td></tr>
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
  core/            REST client, mock server, account, theme, shared widgets
  domain/          maps, hierarchy, layout, outline format, library, history
  data/            JSON mapping, repositories and the mock seed
  presentation/    cubits, pages, canvas and painters
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/maps` | `id`, `title`, `createdAt`, `updatedAt`, `layout`, `folderId`, `favourite`, `deletedAt`, `nodes` [{`id`, `text`, `x`, `y`, `color`, `notes`, `marker`, `status`, `due`, `linkedMapId`, `collapsed`}], `links` [{`from`, `to`}] |
| `/folders` | `id`, `name`, `color` (ARGB integer) |
| `/versions` | `id`, `label`, `savedAt`, `map` (a full map) |
| `/templates` | `id`, `title`, `outline` (indented text) |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the outline format, structure edits, all layouts, undo history, tasks and trash retention.

## Limitations

- Data lives in an on-device mock backend. There is no shared editing.
- Undo history lasts until the app closes; versions are permanent.
- Export is text only. Images and PDF are not produced.
- The canvas is limited to 3200 x 3200 points.
