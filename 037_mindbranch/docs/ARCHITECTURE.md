# Architecture

Feature code is layered; `lib/core` holds the REST client, mock backend, state
primitives and design system.

```
mindbranch/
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
    app_test.dart                  smoke test and end-to-end flows
    domain_test.dart               outline, structure, layout, history, tasks
    screenshots_test.dart          opens every screen, writes screenshots/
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

If your payload differs, change only the mapper in the `data/` folder.

## Map model

A map stores nodes with canvas positions and a flat list of links. `MapTree` derives
the hierarchy from the links, so the canvas, the outline and the presentation always
agree. `arrange` computes positions from estimated node sizes without rendering.
Every edit goes through `HistoryCubit.commit`, which saves the map and records the
previous state for undo.
