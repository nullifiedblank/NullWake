# NullWake Build Instructions

## Prerequisites
- Flutter SDK installed (3.5.3 or later)
- Android Studio / Xcode installed
- Connected device or emulator

## Android Build

### Generate APK
To generate a release APK:
```bash
flutter build apk --release
```
The APK will be located at `build/app/outputs/flutter-apk/app-release.apk`.

### Generate App Bundle (AAB)
To generate an App Bundle for Google Play:
```bash
flutter build appbundle --release
```
The AAB will be located at `build/app/outputs/bundle/release/app-release.aab`.

## iOS Build

### Archive
To build for iOS, you must have Xcode installed and a valid signing identity.
```bash
flutter build ios --release
```
Then open `ios/Runner.xcworkspace` in Xcode to archive and distribute.

## Running Locally

To run the app on a connected device in debug mode:
```bash
flutter run
```

## Testing

To run unit tests:
```bash
flutter test
```
