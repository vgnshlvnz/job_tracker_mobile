# Flutter Android App Setup Guide

## Complete Installation & Running Instructions

### Step 1: Install Flutter SDK

#### On Linux (Your System)

```bash
# Option 1: Using Snap (Easiest)
sudo snap install flutter --classic

# Option 2: Manual Installation
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Verify installation
flutter --version
flutter doctor
```

### Step 2: Install Android Development Tools

```bash
# Install Android Studio (includes Android SDK)
sudo snap install android-studio --classic

# OR install Android command line tools only
mkdir -p ~/Android/Sdk
cd ~/Android/Sdk
wget https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip
unzip commandlinetools-linux-9477386_latest.zip

# Set environment variables
echo 'export ANDROID_HOME=$HOME/Android/Sdk' >> ~/.bashrc
echo 'export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin' >> ~/.bashrc
echo 'export PATH=$PATH:$ANDROID_HOME/platform-tools' >> ~/.bashrc
source ~/.bashrc

# Accept Android licenses
flutter doctor --android-licenses
```

### Step 3: Setup Project Dependencies

```bash
cd /home/agh0ri/job_tracker_mobile

# Install all Flutter dependencies
flutter pub get

# Verify everything is working
flutter doctor -v
```

You should see output like:
```
[✓] Flutter (Channel stable, 3.16.0, on Linux)
[✓] Android toolchain - develop for Android devices
[✓] Android Studio
```

### Step 4: Configure Backend Connection

Edit the backend URL to match your Flask server:

```bash
# Edit the API service file
nano lib/services/api_service.dart

# Change line 9 to your Flask backend IP:
# static const String baseUrl = 'http://192.168.88.253:5000/api';
```

**Important Network Notes:**
- If using Android Emulator: Use `http://10.0.2.2:5000/api` (10.0.2.2 maps to localhost)
- If using Physical Device: Use your computer's local IP (e.g., `http://192.168.88.253:5000/api`)
- Make sure Flask is running: `python3 /home/agh0ri/job-tracker-app/app.py`

### Step 5: Run the App

#### Option A: Using Physical Android Device

1. **Enable Developer Options on your phone:**
   - Go to Settings > About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings > Developer Options
   - Enable "USB Debugging"

2. **Connect phone via USB:**
   ```bash
   # Check device is connected
   flutter devices

   # You should see your device listed
   # Run the app
   flutter run
   ```

#### Option B: Using Android Emulator

1. **Create an emulator:**
   ```bash
   # List available emulators
   flutter emulators

   # Create a new emulator (if none exist)
   # Open Android Studio > Tools > Device Manager > Create Device
   # Or use command line:
   avdmanager create avd -n Pixel_6 -k "system-images;android-33;google_apis;x86_64"
   ```

2. **Start emulator and run app:**
   ```bash
   # Start emulator
   flutter emulators --launch <emulator-id>

   # Or start from Android Studio

   # Run the app
   flutter run
   ```

### Step 6: Build APK (Optional)

To create an installable APK file:

```bash
# Debug APK (for testing)
flutter build apk --debug

# Release APK (for production)
flutter build apk --release

# APK location: build/app/outputs/flutter-apk/app-release.apk
```

Install on phone:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Troubleshooting

### "flutter: command not found"

```bash
# Make sure Flutter is in PATH
echo $PATH | grep flutter

# If not, add to ~/.bashrc
export PATH="$HOME/flutter/bin:$PATH"
source ~/.bashrc
```

### "Android SDK not found"

```bash
flutter config --android-sdk ~/Android/Sdk
flutter doctor --android-licenses
```

### "Cannot connect to backend"

1. Check Flask is running:
   ```bash
   curl http://192.168.88.253:5000/api/config/statuses
   ```

2. Check firewall isn't blocking port 5000:
   ```bash
   sudo ufw allow 5000
   ```

3. For emulator, use `10.0.2.2` instead of `localhost` or `127.0.0.1`

4. Update `lib/services/api_service.dart` with correct IP

### "Dependencies not found"

```bash
flutter clean
flutter pub get
flutter run
```

### "Gradle build failed"

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter run
```

## Quick Start Commands

```bash
# 1. Navigate to project
cd /home/agh0ri/job_tracker_mobile

# 2. Get dependencies
flutter pub get

# 3. Check everything is ready
flutter doctor

# 4. Connect device or start emulator

# 5. Run app
flutter run

# Hot reload: Press 'r' in terminal
# Hot restart: Press 'R' in terminal
# Quit: Press 'q' in terminal
```

## What You Have Now

### Backend (Flask - Already Done)
✅ REST API endpoints at `/api/*`
✅ SQLite database with job applications
✅ Notification system
✅ YAML configuration

### Mobile App (Flutter - Just Created)
✅ Applications list screen
✅ Dark mode support
✅ Pull-to-refresh
✅ Filter by status
✅ Delete applications
✅ API integration with Flask backend

### Features Working
- View all job applications
- Filter by status
- Pull to refresh
- Delete applications
- Dark/Light theme toggle
- Responsive UI
- Error handling

### Next Steps to Implement
- Application detail screen
- Add/Edit application form
- Notifications screen (3 tabs)
- Dashboard with charts
- File upload (CV/Resume)
- Local notifications

## Testing the App

1. **Start Flask Backend:**
   ```bash
   cd /home/agh0ri/job-tracker-app
   python3 app.py
   ```

2. **Run Flutter App:**
   ```bash
   cd /home/agh0ri/job_tracker_mobile
   flutter run
   ```

3. **Test Features:**
   - Applications should load from your database
   - Try filtering by status
   - Pull down to refresh
   - Toggle dark mode
   - Delete an application (confirm dialog appears)

## Need Help?

Run diagnostics:
```bash
flutter doctor -v
flutter devices
```

Check logs:
```bash
flutter logs
```

## Resources

- Flutter Docs: https://docs.flutter.dev
- Provider Package: https://pub.dev/packages/provider
- HTTP Package: https://pub.dev/packages/http
