# Architecture

Feature code is layered; `lib/core` holds the REST client, mock backend, state
primitives and design system.

```
timesheet_pro/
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
    domain_test.dart               money, weeks, timer, invoices, alerts, CSV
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

## Billing rules

Money is stored in whole cents. A billable entry is rounded on its own (setting:
exact, 5, 6, 15 or 30 minutes), multiplied by the project rate and rounded to the
nearest cent. `BillableWork` collects what a client has not been charged for, and
`issueInvoice` stores the invoice before it marks the work, one record at a time.
`lockReason` is the single place that decides whether an entry may change.
