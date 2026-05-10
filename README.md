# FlickMatch Flutter App

Flutter implementation of FlickMatch using:
- MVC structure (`models`, `views`, `controllers`)
- Riverpod state management
- Firebase Auth/Firestore scaffolding
- TMDB-powered movie recommendations

## Implemented

- Reference-style taste profile swipe flow with 20 preference cards
- Like/Skip actions with drag, buttons, progress indicator, and keyboard support
- Keyboard support (Right = Like, Left = Skip)
- TMDB `/discover/movie` recommendation generation from liked/skipped swipes
- Offline fallback recommendations when TMDB credentials are missing/unavailable
- Results screen with posters when TMDB provides poster paths
- Watchlist save/remove with local persistence (`SharedPreferences`)
- Watchlist screen
- Share recommendations (`share_plus`, clipboard fallback)
- Restart flow from results
- Firebase packages, guarded initialization, and typed Firestore model/repository scaffolding
- Structured JSON logging for app functions, API calls, DB calls, req/res payloads, and errors

## TMDB

Pass the TMDB read access token at run time so it is not committed to source:

```sh
flutter run --dart-define=TMDB_READ_ACCESS_TOKEN=your_token_here
```

You can also use the v3 API key if needed:

```sh
flutter run --dart-define=TMDB_API_KEY=your_api_key_here
```

## Review Markers

The code contains `REVIEW:` markers for uncertain/integration items.

## Structure

```text
lib/
  core/theme/
  models/
  services/
  controllers/
  views/
    screens/
    widgets/
```

## Firebase

See `docs/firebase-setup.md` for the project configuration steps and Firestore
collection names.
