# Project Structure

## Root Level
- `lib/` - Main application source code
- `assets/` - Static resources (images, icons, lottie animations)
- `android/` - Android-specific configuration and build files
- `ios/` - iOS-specific configuration and build files
- `web/` - Web platform files
- `test/` - Unit and widget tests

## Core Application Structure (`lib/`)

### Configuration (`lib/config/`)
- `constants.dart` - App-wide constants (padding, radius, app name)
- `colors.dart` & `color_schemes.g.dart` - Color definitions and Material 3 schemes
- `theme.dart` - App theme configuration
- `endpoint.dart` - API endpoint definitions
- `keys.dart` - SharedPreferences keys and constants
- `strings.dart` - Static text strings
- `icons.dart`, `images.dart`, `lottie.dart` - Asset path definitions
- `utils.dart` - Utility functions

### Models (`lib/models/`)
- Data classes with JSON serialization (`.g.dart` files are generated)
- Response models for API communication
- User and transaction models

### Services (`lib/services/`)
- `api_client.dart` - HTTP client configuration with interceptors
- Service classes for different domains (auth, payment, wallet, etc.)
- Business logic abstraction layer

### State Management (`lib/reactive/`)
- `blocs/` - BLoC classes for state management
- `providers/` - Provider classes for app-wide state

### UI Layer (`lib/pages/`)
- Organized by feature domains:
  - `auth/` - Authentication screens
  - `home/` - Dashboard and main app screens
  - `payment/` - Payment-related screens
  - `add_money/` - Wallet top-up screens
  - `receiveMoney/` - Money receiving screens
  - `intro_and_splash/` - Onboarding screens

### Shared Components (`lib/widgets/`)
- Reusable UI components
- Custom form fields
- Platform-specific implementations

### Utilities (`lib/utilities/`)
- Helper functions and utility classes
- Preferences management
- Connection handling
- String manipulation APIs

## Naming Conventions
- Files: snake_case (e.g., `payment_service.dart`)
- Classes: PascalCase (e.g., `PaymentService`)
- Variables/functions: camelCase (e.g., `getUserData`)
- Constants: SCREAMING_SNAKE_CASE with k prefix (e.g., `kAppName`)

## Asset Organization
- `assets/images/` - App images and illustrations
- `assets/icons/` - Custom icons
- `assets/lottie/` - Animation files
- `assets/icon/` - App launcher icons

## Generated Files
- `.g.dart` files are auto-generated for JSON serialization
- Run `flutter pub run build_runner build` to regenerate
- Never edit generated files manually