# PageTurner

An e-reader for good stories: real pages in the type you like, highlights that stay put, and a word list
that teaches itself to you.

## Features

**Reader**
- Pages measured for your screen, font, size, spacing and margins; no line is ever cut
- Your place, bookmarks and highlights are tied to the text, so changing the font never moves them
- Four page colours, serif or sans, optional night page after nine
- Contents with chapters, bookmarks and notes; full-text search inside the book
- Time left in the chapter, based on your own reading speed

**Notes and words**
- Press and hold a sentence to highlight it in three colours, add a note or copy the quote
- Press and hold a word to look it up in the built-in dictionary and save it
- Flash cards with spaced repetition: five levels, forgotten words return in the same session
- Notebook of every highlight, filtered by book and exported as Markdown

**Library**
- Filter by reading status, sort by recent, title or author, and search
- Your own shelves: create, rename, delete with undo, choose books
- Discover the catalogue by genre and by length at your pace; an end page suggests what to read next
- Rate and review finished books; start any book again

**Habit**
- Daily minutes goal and yearly book goal, streak and best streak
- Reading time that counts honestly: idle pages are capped and flipped pages are ignored
- Week chart, comparison with the week before and a twelve-week heatmap

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_highlights.png" alt="Onboarding highlights" width="200"><br><sub>Onboarding highlights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_reading_now.png" alt="Reading now" width="200"><br><sub>Reading now</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_shelf.png" alt="Shelf" width="200"><br><sub>Shelf</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_book.png" alt="Book" width="200"><br><sub>Book</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_reader.png" alt="Reader" width="200"><br><sub>Reader</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_reader_chapter.png" alt="Reader chapter" width="200"><br><sub>Reader chapter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_look_up_and_highlight.png" alt="Look up and highlight" width="200"><br><sub>Look up and highlight</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_page_style.png" alt="Page style" width="200"><br><sub>Page style</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_contents.png" alt="Contents" width="200"><br><sub>Contents</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_search_in_book.png" alt="Search in book" width="200"><br><sub>Search in book</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_the_end.png" alt="The end" width="200"><br><sub>The end</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_notebook.png" alt="Notebook" width="200"><br><sub>Notebook</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_words.png" alt="Words" width="200"><br><sub>Words</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_practice.png" alt="Practice" width="200"><br><sub>Practice</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_reading_now_dark.png" alt="Reading now dark" width="200"><br><sub>Reading now dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you), or create your own.

## Architecture

```
lib/
  core/          REST client, mock server, session, theme, shared widgets
  domain/        books, progress, annotations, text tools, habit, vocabulary
  data/          JSON mappers, seeds and the built-in dictionary
  presentation/  settings cubit, pages, widgets
    reader/      paginator, page rendering, reading timer, controls
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/books` | id, title, author, genre, year, blurb, color, motif, chapters[] {title, text}, communityStars, isInLibrary, stars, review |
| `/progress` | id (book), chapter, offset, furthestChapter, furthestOffset, lastReadAt, finishedAt |
| `/bookmarks` | id, bookId, chapter, offset, createdAt |
| `/highlights` | id, bookId, chapter, start, end, color, note, createdAt |
| `/shelves` | id, name, bookIds[] |
| `/words` | id (the word), meaning, bookId, sentence, box (1 to 5), dueOn, addedAt |
| `/days` | id (yyyy-MM-dd), date, seconds, words |

Offsets count characters from the start of a chapter. Authentication uses `/auth/login`,
`/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover pagination at several sizes, progress, streaks, reading credit, sentence detection,
search, the dictionary and spaced repetition. Flow tests cover turning and bookmarking a page,
highlighting a sentence and a full practice session. Every screen is also rendered at 390x844 and
360x640.

## Limitations

- The catalogue is ten original short books by fictional authors, served by an in-memory mock server.
- EPUB and PDF files cannot be imported.
- The dictionary covers the unusual words of the demo books; you can add your own meanings.
- Highlights mark whole sentences.
- There are no reminders outside the app.
