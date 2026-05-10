# Firebase Setup

The app now includes Firebase packages, startup initialization, and a typed
Firestore repository. It starts safely even before real Firebase project values
are present.

## Recommended project configuration

Run FlutterFire from the project root after creating a Firebase project:

```sh
dart pub global activate flutterfire_cli
flutterfire configure
```

That command should generate a real `lib/firebase_options.dart` file for the
Firebase apps you select.

## Google sign-in on Android

Firebase Auth requires the Android app's signing certificate fingerprints before
Google sign-in will work. If the log shows
`[firebase_auth/invalid-cert-hash]`, add these debug fingerprints to the
Firebase Android app for package `com.flickmatch.flickmatch`:

```text
SHA-1:   2F:A0:BE:7B:3B:60:0D:2B:6A:9C:54:10:30:82:DC:E4:B0:27:D0:7F
SHA-256: 5E:D3:45:0A:1B:79:60:C3:03:34:94:C6:E6:48:DB:0E:CA:23:AB:37:03:26:49:E8:D3:45:08:55:73:B6:18:56
```

After saving those fingerprints in Firebase Console, download the updated
`google-services.json` and replace `android/app/google-services.json`.
The updated file should include Android OAuth client entries instead of an empty
`oauth_client` array.

You can also register the fingerprints from the Firebase CLI after logging in:

```sh
firebase login --reauth
firebase apps:android:sha:create 1:1060107297890:android:ff1cd89951e9510db39d3b 2F:A0:BE:7B:3B:60:0D:2B:6A:9C:54:10:30:82:DC:E4:B0:27:D0:7F
firebase apps:android:sha:create 1:1060107297890:android:ff1cd89951e9510db39d3b 5E:D3:45:0A:1B:79:60:C3:03:34:94:C6:E6:48:DB:0E:CA:23:AB:37:03:26:49:E8:D3:45:08:55:73:B6:18:56
```

Important: Firebase project IDs must be lowercase and can only contain
alphanumeric characters and dashes. If project creation fails with a quota
error, you will need to delete an older Google Cloud/Firebase project or use a
different Google account before running `flutterfire configure` again.

## Temporary dart-define configuration

If you do not want to generate `firebase_options.dart` yet, the placeholder file
also accepts these values:

```sh
flutter run \
  --dart-define=FIREBASE_PROJECT_ID=your-project-id \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id \
  --dart-define=FIREBASE_STORAGE_BUCKET=your-project-id.firebasestorage.app \
  --dart-define=FIREBASE_API_KEY=your-api-key \
  --dart-define=FIREBASE_APP_ID=your-platform-app-id
```

Platform-specific overrides are also supported:

- `FIREBASE_ANDROID_API_KEY`
- `FIREBASE_ANDROID_APP_ID`
- `FIREBASE_IOS_API_KEY`
- `FIREBASE_IOS_APP_ID`
- `FIREBASE_WEB_API_KEY`
- `FIREBASE_WEB_APP_ID`
- `FIREBASE_AUTH_DOMAIN`
- `FIREBASE_MEASUREMENT_ID`

## Firestore collections

The repository currently writes to these top-level collections:

- `users`
- `userPreferences`
- `tasteProfiles`
- `recommendationSessions`
- `recommendationItems`
- `watchlistItems`
- `feedback`
- `appSettings`
