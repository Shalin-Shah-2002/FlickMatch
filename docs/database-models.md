# FlickMatch Database Model Guide

This document lists the data models FlickMatch should store if the app moves from in-memory and SharedPreferences storage to a real local or remote database.

## What should be stored

Store only data that must survive app restarts, device changes, or sync to a backend.

Good candidates for database storage:

- user identity and app preferences
- onboarding answers and taste signals
- generated recommendation history
- watchlist items
- feedback on recommendations

Do not store transient UI state such as loading, selected tab, current swipe index, or computed flags like isComplete and isSaved.

## Current Models In Code

These models already exist in the app:

- `PreferenceCardModel` - defines an onboarding card shown to the user
- `RecommendationItem` - defines a generated movie or anime recommendation

## Recommended Database Models

### 1. UserModel

Stores the app user.

Fields:

- id
- name
- email or authId
- createdAt
- updatedAt
- onboardingCompleted

Why it exists:

- needed to tie preferences, recommendations, and watchlist entries to one person

### 2. PreferenceCardModel

This is mostly app content, not user data.

If stored in DB, fields should be:

- id
- label
- description
- iconKey or iconName
- category

Notes:

- `IconData` should not be stored directly
- store a string key or asset name instead

### 3. UserPreferenceModel

Stores what the user liked or skipped during onboarding.

Fields:

- id
- userId
- cardId
- action such as liked or skipped
- category
- createdAt

Why it exists:

- this is the real persistence layer for onboarding taste collection

### 4. TasteProfileModel

Optional summary model built from user preferences.

Fields:

- id
- userId
- favoriteGenres
- favoriteMoods
- knownTitles
- updatedAt

Why it exists:

- useful if recommendation generation needs a compact profile instead of raw swipe history

### 5. RecommendationSessionModel

Stores one recommendation generation run.

Fields:

- id
- userId
- createdAt
- sourceVersion
- inputSummary
- status

Why it exists:

- lets you reproduce or audit a recommendation batch later

### 6. RecommendationItem

Stores each recommendation result.

Fields:

- id
- sessionId
- title
- type
- year
- rating
- reasoning
- genres
- posterUrl
- trailerUrl
- watchPlatforms

Why it exists:

- matches the current `RecommendationItem` model in the app
- lets you save recommendation history beyond the current session

### 7. WatchlistItemModel

Stores saved recommendations.

Fields:

- id
- userId
- recommendationId
- savedAt
- note or tags if needed

Why it exists:

- this replaces the current SharedPreferences-based watchlist storage

Current implementation note:

- watchlist persistence is currently handled in `WatchlistController` using SharedPreferences

### 8. FeedbackModel

Optional model for quality feedback.

Fields:

- id
- userId
- recommendationId
- rating or thumbsUp
- comment
- createdAt

Why it exists:

- helps improve future recommendations

### 9. AppSettingsModel

Optional model for app-level settings.

Fields:

- id
- userId
- themeMode
- onboardingCompleted
- lastOpenedScreen
- lastSyncAt

Why it exists:

- useful if you want the app to restore state between sessions

## Suggested Relationships

- one user has many user preferences
- one user has many recommendation sessions
- one recommendation session has many recommendation items
- one user has many watchlist items
- one recommendation item can be linked to one watchlist item
- one user can have many feedback records

## What Should Stay In State Management

These should remain in Riverpod controllers or view state, not database tables:

- current onboarding index
- loading / success / error state
- current screen or flow stage
- selected card in the UI
- derived values like isComplete and isSaved

## Minimum Viable DB Set

If you want the simplest useful database first, start with:

- UserModel
- UserPreferenceModel
- RecommendationSessionModel
- RecommendationItem
- WatchlistItemModel

This is enough to persist onboarding, generate history, and save favorites.

## Migration Note

If the app grows later, you can move these models to:

- SQLite or Drift for local persistence
- Isar for a lightweight local database
- Supabase or another backend if you want sync across devices
