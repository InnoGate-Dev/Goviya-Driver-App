# Goviya Driver App

Goviya Driver is a cross-platform Flutter application for drivers connected to the Goviya ecosystem. It provides the mobile experience and native integrations needed to receive work, manage deliveries, and communicate with backend services.

## Features

- Cross-platform Android and iOS application
- Firebase Core, Authentication, and Cloud Firestore integration
- Firebase Cloud Messaging notifications
- Local notifications and timezone handling
- Shared preferences for local application state
- Native splash screen and launcher icon configuration
- Cupertino and Material design support

## Tech Stack

- Flutter and Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Messaging
- Flutter Local Notifications
- Shared Preferences
- URL Launcher
- Material and Cupertino widgets
- Android and iOS native projects

## Project Structure

```text
.
├── android/             # Android platform project
├── ios/                 # iOS platform project
├── assets/              # Images and bundled application assets
├── lib/                 # Dart application source code
├── test/                # Flutter widget and unit tests
├── .fvmrc               # Flutter Version Manager configuration
├── analysis_options.yaml
├── pubspec.yaml
└── pubspec.lock
```

## Prerequisites

- Flutter SDK compatible with Dart `^3.7.2`
- Flutter Version Manager (FVM), optional but recommended
- Android Studio or a compatible Android SDK
- Xcode and CocoaPods for iOS development
- A Firebase project

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/InnoGate-Dev/Goviya-Driver-App.git
cd Goviya-Driver-App
```

### 2. Install Flutter dependencies

Using the installed Flutter SDK:

```bash
flutter pub get
```

Or, with FVM:

```bash
fvm install
fvm flutter pub get
```

### 3. Configure Firebase

Configure Firebase for Android and iOS using the Firebase project associated with the Goviya services.

Typical setup steps:

1. Create or select a Firebase project.
2. Register the Android application package.
3. Download `google-services.json` and place it in `android/app/`.
4. Register the iOS application bundle identifier.
5. Download `GoogleService-Info.plist` and place it in `ios/Runner/`.
6. Initialize Firebase in the application before running it.

Do not commit private API keys, service-account credentials, or production configuration secrets.

### 4. Run the application

List available devices:

```bash
flutter devices
```

Run on a connected device or emulator:

```bash
flutter run
```

Using FVM:

```bash
fvm flutter run
```

## Development Commands

```bash
flutter pub get       # Install dependencies
flutter analyze       # Run static analysis
flutter test          # Run tests
flutter run           # Run the app in debug mode
flutter build apk     # Build an Android APK
flutter build appbundle
                      # Build an Android App Bundle
flutter build ios     # Build the iOS application
```

With FVM, prefix these commands with `fvm`, for example:

```bash
fvm flutter analyze
fvm flutter test
```

## Configuration

The application declares bundled assets in `pubspec.yaml`. The `assets/` directory can contain images and other runtime resources.

The project also includes configuration for:

- `flutter_native_splash`
- `flutter_launcher_icons`
- Firebase dependencies
- Android and iOS platforms
- Shared Preferences
- Local notifications

Review `pubspec.yaml` and the platform folders when updating package names, application identifiers, icons, splash screens, or platform permissions.

## Testing

Run the complete test suite from the repository root:

```bash
flutter test
```

Tests are located in the `test/` directory.

## Android Build

```bash
flutter build apk --release
flutter build appbundle --release
```

Release build outputs are generated under `build/app/outputs/`.

## iOS Build

On macOS:

```bash
flutter build ios --release
```

Open the generated workspace in Xcode to configure signing and distribute the application.

## License

No license has been declared for this repository. A license must be added before the project can be considered openly licensed for reuse or distribution.
