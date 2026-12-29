# BookNest

A reading app for classic books, built with Flutter. Its pages turn like a book’s, and the lines you save come back later so you remember what you read.

It runs two ways from one codebase: with Firebase (accounts, sync, reviews), or as a **demo with no login and no backend**, which is what the web version uses.

| Home | Book | Reader | Look back | Dark mode |
|---|---|---|---|---|
| <img src="screenshots/home.png" width="160" alt="Home screen with the current book and daily goal"> | <img src="screenshots/book.png" width="160" alt="Book page for The Time Machine"> | <img src="screenshots/reader.png" width="160" alt="Reader showing Jekyll and Hyde"> | <img src="screenshots/recall.png" width="160" alt="A saved quote with the book it came from revealed"> | <img src="screenshots/dark.png" width="160" alt="Home screen in dark mode"> |

![Home on a wide screen](screenshots/desktop.png)

![The reader showing two pages side by side](screenshots/reader-desktop.png)

## What it does

- **Reader**: text that reflows, four page colours, three typefaces, adjustable size and spacing, contents, bookmarks, and pages left in the chapter. PDF books open in a separate reader.
- **Pages that turn**: swipe, tap the edges, use the arrow keys or the mouse wheel. Wide screens show two pages side by side. Scrolling is a setting away.
- **Journal**: select a passage and save it with your thoughts, a mood and the book it came from.
- **Look back**: saved quotes return after 2, 7, 21, 60 and 180 days. Recall the book, reveal the answer, and say whether you remembered it.
- **Progress**: your place in every book, a daily goal, streaks, and minutes per day. Time only counts while you are turning pages.
- **Discover**: search by title, author or theme, filter by genre, sort by length or age.
- **Library**: Reading, Saved and Finished shelves.
- **Layouts** for phones and wide screens, light and dark themes, and support for large text.

## Run it

Needs Flutter 3.41 or newer.

```bash
git clone https://github.com/RohitManvar/BookNestFlutter.git
cd BookNestFlutter
flutter pub get
flutter run --dart-define=DEMO=true
```

### With Firebase

1. Run `flutterfire configure` for your own project. This creates `google-services.json`, which is not in the repository.
2. Turn on Email/Password sign-in and Realtime Database.
3. In an empty database, import `assets/catalog/books.json` at the `/books` node.
4. Run `flutter run`. To offer checkout for paid books, add `--dart-define=RAZORPAY_KEY=...`.

Purchases are currently recorded by the app itself. Verify payments on a server before selling anything.

## How it is built

```
lib/
  core/          routing, configuration, AppDatabase (Firebase or on-device)
  models/        Book, BookText, ReadingProgress, journal entries, reviews
  repositories/  data access, written once against AppDatabase
  providers/     Riverpod state; changes show at once and roll back on failure
  pages/ auth/ widgets/
```

Demo mode swaps four providers (see `demoOverrides` in `lib/main.dart`). The tests use the same overrides to drive the whole app without a backend.

```bash
flutter analyze
flutter test
```

Pushing to `main` runs both, then publishes the demo to GitHub Pages.

## Credits

The bundled books are in the public domain and come from [Project Gutenberg](https://www.gutenberg.org). Covers use public-domain paintings, credited on each book's page. Typefaces are Literata, Figtree and Atkinson Hyperlegible, under the SIL Open Font License.
