# Job Tracker Mobile

Flutter Android app for tracking job applications, connected to the Flask backend.

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio or VS Code with Flutter extensions
- Android SDK
- Running Flask backend at `http://192.168.88.253:5000`

## Installation

1. **Install Flutter SDK**
   ```bash
   # Download from https://flutter.dev/docs/get-started/install
   # Or use snap on Linux:
   sudo snap install flutter --classic
   ```

2. **Install dependencies**
   ```bash
   cd job_tracker_mobile
   flutter pub get
   ```

3. **Configure backend URL**
   Edit `lib/services/api_service.dart` and set your Flask backend IP:
   ```dart
   static const String baseUrl = 'http://192.168.88.253:5000/api';
   ```

4. **Run the app**
   ```bash
   # Connect Android device or start emulator
   flutter devices

   # Run app
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   ├── application.dart           # Application model
│   └── notification.dart          # Notification model
├── services/
│   ├── api_service.dart           # HTTP API client
│   └── notification_service.dart  # Local notifications
├── providers/
│   ├── theme_provider.dart        # Dark mode state
│   ├── application_provider.dart  # Application state
│   └── notification_provider.dart # Notification state
├── screens/
│   ├── home_screen.dart           # Main navigation
│   ├── applications_screen.dart   # Applications list
│   ├── application_detail_screen.dart
│   ├── add_application_screen.dart
│   ├── notifications_screen.dart  # Notifications (3 tabs)
│   └── dashboard_screen.dart      # Charts & stats
└── widgets/
    ├── application_card.dart      # Application list item
    ├── notification_card.dart     # Notification list item
    └── status_badge.dart          # Status indicator
```

## Features

- ✅ View all job applications
- ✅ Add/Edit/Delete applications
- ✅ Update application status (with workflow validation)
- ✅ View notifications (Upcoming, Expired, Removed)
- ✅ Snooze notifications
- ✅ Dismiss notifications
- ✅ Dashboard with charts
- ✅ Dark mode support
- ✅ Local notifications
- ✅ Pull to refresh

## API Endpoints Used

### Applications
- `GET /api/applications` - List all applications
- `GET /api/applications/:id` - Get single application
- `POST /api/applications` - Create application
- `PUT /api/applications/:id` - Update application
- `DELETE /api/applications/:id` - Delete application
- `PUT /api/applications/:id/status` - Update status

### Notifications
- `GET /api/notifications?tab=upcoming&days=7` - Get notifications
- `GET /api/notifications/:id` - Get single notification
- `POST /api/notifications/:id/dismiss` - Dismiss notification
- `POST /api/notifications/:id/snooze` - Snooze notification
- `POST /api/notifications/:id/mark-done` - Mark as done
- `GET /api/notifications/counts` - Get counts for tabs

### Dashboard
- `GET /api/dashboard/stats` - Get dashboard statistics

### Configuration
- `GET /api/config/statuses` - Get available statuses
- `GET /api/config/stages` - Get pipeline stages

## Building APK

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

## Running Tests

```bash
flutter test
```

## Troubleshooting

### Cannot connect to Flask backend

1. Make sure Flask is running: `python3 app.py`
2. Check backend is accessible: `curl http://192.168.88.253:5000/api/config/statuses`
3. Update IP in `lib/services/api_service.dart` if network changed
4. For emulator, use `10.0.2.2` instead of `localhost`

### Build errors

```bash
flutter clean
flutter pub get
flutter run
```

## Todo

- [ ] File upload support (CV/resume)
- [ ] Offline mode with local database sync
- [ ] Calendar integration
- [ ] Push notifications
- [ ] Biometric authentication
