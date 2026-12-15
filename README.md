# CampusConnect

CampusConnect is a Flutter app for university events and announcements. Students can find events, register for them, carry a QR ticket, read official news, view certificates and send feedback.

It was developed as the final project of the Mobile Application Development course at Riphah International University.

## Features

- Email sign up and login, Google sign in and password reset
- Live list of approved events with search and category filters
- Event details with seats, capacity and registration deadline
- Registration and cancellation, each with a confirmation dialog
- QR ticket for every registration
- Announcements by category, with important notices first
- Certificates that can be viewed and shared as PDF
- Star rating and comments for attended events
- Profile picture, light and dark themes, and an offline banner

## Screenshots

The pictures of events, tickets and feedback use sample data.

| Login | Home | Event details |
| --- | --- | --- |
| <img src="docs/screenshots/login.png" width="230" alt="Login screen"> | <img src="docs/screenshots/home.png" width="230" alt="Home screen with upcoming events"> | <img src="docs/screenshots/event_details.png" width="230" alt="Event details with the Register Now button"> |

| My Events | QR ticket | Feedback |
| --- | --- | --- |
| <img src="docs/screenshots/my_events.png" width="230" alt="My Events, Upcoming tab"> | <img src="docs/screenshots/qr_ticket.png" width="230" alt="QR ticket for an event"> | <img src="docs/screenshots/feedback.png" width="230" alt="Feedback form with star rating"> |

## Technology

| Area | Used in this project |
| --- | --- |
| App | Flutter 3.47.5, Dart 3.13.4 |
| State management | Provider |
| Accounts | Firebase Authentication, Google Sign-In |
| Database | Cloud Firestore with offline persistence |
| Notifications | Firebase Cloud Messaging, flutter_local_notifications |
| Images | Cloudinary |
| Tickets and certificates | qr_flutter, pdf, printing |

## Project structure

```
lib/
  main.dart        App start, Firebase setup and providers
  models/          Event, announcement and certificate data
  providers/       Shared state: auth, events, announcements, theme, connectivity
  screens/         One folder for each feature
  services/        Firebase, Cloudinary, notification and PDF code
  theme/           Light and dark themes
  utils/           Constants and helper functions
  widgets/         Reusable widgets
test/              Automated tests
docs/              SRS, system design, project plan and screenshots
```

## Setup

You need Flutter, Android Studio with an emulator or a connected phone, and a Firebase project.

1. Clone the repository and get the packages.

   ```
   git clone https://github.com/DanyaalKarim/campus_connect.git
   cd campus_connect
   flutter pub get
   ```

2. Add the Firebase configuration. These two files are private and are not in the repository:

   - `android/app/google-services.json`
   - `lib/firebase_options.dart`

   To use your own Firebase project, enable Email/Password and Google sign in, create a Firestore database, and run `flutterfire configure`.

3. Run the app.

   ```
   flutter run
   ```

Events and announcements are read from Firestore. The app has no screen for creating them, so add them in the Firebase console. An event is shown only when its `status` is `approved`.

## Build and test

```
flutter test
flutter build apk --release
```

The APK is saved as `build/app/outputs/flutter-apk/app-release.apk`.

## Known limitations

- Registration does not use a Firestore transaction, so two students taking the last seat together could exceed the capacity.
- Attendance scanning is not part of the mobile app.
- The notification switch in Settings saves a preference but does not stop messages.

## Author

Danyaal Karim, Riphah International University
