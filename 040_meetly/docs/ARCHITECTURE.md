# Architecture

Feature code is layered; `lib/core` holds the REST client, mock backend, state
primitives and design system.

```
meetly/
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
    domain_test.dart               follow-ups, live clock, scheduling, minutes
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

## Running a meeting

Topics, decisions and actions are stored inside their meeting, so a meeting is saved
in one request. `LiveSession` records which topic is being discussed and since when;
elapsed time is always computed from that timestamp, never counted. `LiveCubit`
persists it, so the clock is still right after a restart. `planNext` builds the
follow-up meeting from unfinished topics, parked topics and open actions.
