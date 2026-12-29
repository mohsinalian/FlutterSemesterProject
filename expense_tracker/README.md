# Personal Expense Tracker
Syed Mohsin Ali, Roll No. 2302, BSIT 7th Semester, Mobile Application Development

## Build the APK
Needs the Flutter SDK (current stable) and Android Studio. Internet is needed for setup only.
Open a terminal in this `expense_tracker` folder:

    flutter doctor
    flutter create --platforms=android --org com.mohsin --project-name expense_tracker .
    flutter pub get
    flutter analyze
    flutter test
    flutter run
    flutter build apk --release

The first `flutter create` adds the `android` folder and keeps the existing code.
APK: `build/app/outputs/flutter-apk/app-release.apk`
Optional: set `android:label="Expense Tracker"` in `android/app/src/main/AndroidManifest.xml`.

## Check before submitting
- Sign up, log out, log in; try a wrong password and a repeated email.
- Add, edit and delete a transaction; try search and both filters.
- Close and reopen the app: the data and login should remain.
- A second account must not see the first account's data.

## Screenshots
Settings > Load sample data, then capture: Login, Sign-up, Dashboard, Add, Edit,
History, Search and filter, Statistics, Settings.
