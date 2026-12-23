# Architecture

Feature code is layered; `lib/core` holds the REST client, mock backend, state
primitives and design system.

```
pageturner/
  lib/
    core/                          REST client, mock server, theme, widgets, charts
    main.dart                      entry point: creates AppServices, runs the app
    app.dart                       Brand, providers, AppShell tabs (composition root)
    domain/                        entities and pure business rules (no Flutter UI)
    data/                          JSON mappers, repositories, mock_seed.dart
    presentation/
      cubits/                      app-specific state
      pages/                       one file per screen
      widgets/                     widgets shared between screens
  test/
    app_test.dart                  smoke test plus business-rule tests
```

Dependencies point inward: presentation -> domain <- data. Pages never touch
`ApiClient` or JSON; they talk to cubits.

## Connecting a real backend

Every repository speaks REST through `ApiClient`. By default `MockServer` answers
below Dio. To use a real server that exposes the same collections:

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Call | Meaning |
|---|---|
| `GET /items` | list |
| `POST /items` | create |
| `PUT /items/:id` | replace |
| `DELETE /items/:id` | delete |

## Reader

`presentation/reader/paginator.dart` measures real line breaks with `TextPainter` and
cuts each chapter into pages. Positions, bookmarks and highlights are stored as chapter
and character offsets (`Locator`), so they stay valid when the font, the margins or the
screen change. `ReadingTimer` times the open page; `PageCredit` decides what counts.

## Payloads

If your payload differs, change only the mapper in the `data/` folder.
