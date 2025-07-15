# Technology Stack

## Framework & Language
- **Flutter** (Dart SDK >=3.1.3 <4.0.0) - Cross-platform mobile development
- **Firebase** - Backend services (Firestore, Performance, Core)

## State Management & Architecture
- **BLoC Pattern** - Primary state management using `flutter_bloc` and `bloc`
- **Provider** - Secondary state management for app-wide providers
- **GetX** - Navigation and route management

## Key Dependencies
- **Dio** - HTTP client for API communication
- **SharedPreferences** - Local data persistence
- **JSON Serialization** - Code generation with `json_annotation` and `json_serializable`
- **Form Handling** - `flutter_form_builder` with validators
- **UI/UX** - Material Design, Google Fonts, Lottie animations, Shimmer effects
- **Device Features** - Camera (image_picker), QR scanning, contacts, permissions
- **Connectivity** - Network status monitoring

## Build System & Tools
- **Build Runner** - Code generation for JSON serialization
- **Flutter Launcher Icons** - App icon generation
- **Firebase CLI** - Firebase project configuration

## Common Commands
```bash
# Install dependencies
flutter pub get

# Generate code (JSON serialization)
flutter pub run build_runner build

# Generate app icons
flutter pub run flutter_launcher_icons

# Run the app
flutter run

# Build for release
flutter build apk --release
flutter build ios --release

# Analyze code
flutter analyze

# Run tests
flutter test
```

## Development Environment
- Minimum Android SDK: 24
- iOS deployment target: As per Flutter defaults
- Web support enabled
- Firebase project: folomoney-7b5d0