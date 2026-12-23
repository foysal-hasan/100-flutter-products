# Architecture

Feature code is layered; `lib/core` holds the REST client, mock backend, state
primitives and design system.

```
podwave/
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

`PlayerCubit` is the simulated audio engine. It owns only the clock; every rule about
speed, chapters, sleep timers and skipped credits is in `domain/playback.dart`. To play
real audio, replace the timer with the position stream of an audio plugin.

If your payload differs, change only the mapper in the `data/` folder.
