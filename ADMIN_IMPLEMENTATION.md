# Hirafi Admin Dashboard

The admin dashboard is part of the existing Hirafi Flutter app. It provides four screens for managing user accounts, reviewing craftsman applications, viewing reports and editing application settings. The screens use the project's existing Firestore collections and constants.

## Integration and testing

Copy the `lib` folder into the original project without changing its directory structure. If the team has made changes to `login_screen.dart` since this version was prepared, merge the admin dashboard import and the admin role branch rather than replacing the entire file.

No changes to Firebase configuration or Firestore rules are included. Sign in using an existing active admin account. From the project directory, run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Use a test admin account and test records to check Firestore reads and writes before using the screens with production data.

## Implementation notes

The interface uses English labels and the orange accent from the existing home screen. This implementation was reconstructed from the original project ZIP and is not an exact copy of the first admin archive. The current revision reorganizes the code and clarifies its wording without intentionally changing the underlying behavior. The Flutter SDK was not available to compile the app or run its tests.

The existing Firestore rules allow admin writes based on the account's role, including inactive admins. The screens and write transactions also check that the admin account is active, but these checks do not replace or modify server-side rules. Changing a user's status updates Firestore; it does not disable the Firebase Authentication account.

The application review screen displays the stored national ID, not identity document images. Approvals and rejections create notification records in Firestore, but do not send push notifications.

Application settings are saved to `settings/app`. Applying these settings throughout the rest of the app is outside the scope of this patch. Report totals are retrieved from Firestore when the screen loads or when the admin taps refresh. No live Firebase data was changed while preparing this archive.
