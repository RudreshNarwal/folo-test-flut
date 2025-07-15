<!------------------------------------------------------------------------------------
   Add Rules to this file or a short description and have Kiro refine them for you:   
-------------------------------------------------------------------------------------> 

# FoloMoney Flutter App - Development Documentation

## Table of Contents
- [Architecture Overview](#architecture-overview)
- [BLoC Pattern Implementation](#bloc-pattern-implementation)
- [Services Layer](#services-layer)
- [Utilities](#utilities)
- [Widget Standards](#widget-standards)
- [Routing with Get](#routing-with-get)
- [UI/UX Style Guidelines](#uiux-style-guidelines)
- [API Integration](#api-integration)
- [Error Handling](#error-handling)
- [Platform-Specific Implementation](#platform-specific-implementation)
- [File Structure](#file-structure)

---

## Architecture Overview

### Clean Architecture Pattern
```
┌─ UI Layer (Pages/Widgets)
│  ├─ BLoC (Business Logic)
│  └─ Services (Data Layer)
└─ Utilities (Shared Logic)
```

### Core Principles
- **Separation of Concerns**: Each layer has a single responsibility
- **Dependency Injection**: Services injected into BLoCs
- **Reactive Programming**: Stream-based state management
- **Platform Agnostic**: Core logic independent of platform

---

## BLoC Pattern Implementation

### File Structure
```
lib/reactive/blocs/
├─ feature_name/
│  ├─ feature_bloc.dart
│  ├─ feature_event.dart
│  └─ feature_state.dart
```

### Event Naming Convention
```dart
// Events should be descriptive action names
abstract class UserEvent {}

class RetrieveUserEvent extends UserEvent {}
class RegisterUserEvent extends UserEvent {
  final Map<String, dynamic> data;
  RegisterUserEvent({required this.data});
}
class UpdateUserEvent extends UserEvent {
  final Map<String, dynamic> data;
  UpdateUserEvent({required this.data});
}
```

### State Naming Convention
```dart
// States should describe the current status
abstract class UserState {
  const UserState();
}

// Loading states
class RetrievingUserState extends UserState {}
class RegisteringUserState extends UserState {}

// Success states
class UserRetrievedState extends UserState {}
class UserRegisteredState extends UserState {}

// Error states
class RetrievingUserErrorState extends UserState {
  const RetrievingUserErrorState({required this.message});
  final String message;
}
```

### BLoC Implementation Pattern
```dart
class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UninitializedState()) {
    on<RetrieveUserEvent>(_onRetrieveUserEvent);
    on<RegisterUserEvent>(_onRegisterUserEvent);
  }

  final _userService = UserService();

  Future<void> _onRetrieveUserEvent(
    RetrieveUserEvent event, 
    Emitter<UserState> emit
  ) async {
    emit(RetrievingUserState());
    try {
      await _userService.me();
      emit(UserRetrievedState());
    } on Exception catch (e) {
      emit(RetrievingUserErrorState(message: e.toString()));
    }
  }
}
```

### BLoC Usage in Widgets
```dart
// Always use BlocConsumer for both listening and building
BlocConsumer<UserBloc, UserState>(
  listener: (context, state) {
    if (state is UserRegisteredState) {
      Navigator.pushNamed(context, '/success');
    } else if (state is RegisteringUserErrorState) {
      GetFolo.errorSnackBar(context, content: state.message);
    }
  },
  builder: (context, state) {
    if (state is RegisteringUserState) {
      return const FoloLoader();
    }
    return _buildContent();
  },
)
```

---

## Services Layer

### Service Structure
```dart
class FeatureService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);
  
  Future<Model> method({required Map<String, dynamic> data}) async {
    try {
      final response = await _client.post(Endpoint.endpoint, data: data);
      return Model.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
```

### Service Guidelines
- **Static Client**: Use static ApiClient instance
- **Exception Handling**: Always catch DioException and throw ApiException
- **Type Safety**: Return typed models, not raw JSON
- **Parameter Validation**: Validate required parameters

### API Client Pattern
```dart
class ApiClient {
  Dio init({required String baseUrl}) {
    final dio = Dio();
    dio.options.baseUrl = baseUrl;
    dio.interceptors.addAll([
      AppInterceptor(), 
      LogInterceptor(requestBody: true, responseBody: true)
    ]);
    return dio;
  }
}
```

---

## Utilities

### Helper Classes
```dart
class Helper {
  // Platform detection
  static String getPlatform() => kIsWeb ? Keys.web : Platform.isAndroid ? Keys.android : Keys.ios;
  
  // Type conversions
  static int toInt(String? value) => int.tryParse(value ?? '') ?? 0;
  static double toDouble(String? value) => double.tryParse(value ?? '') ?? 0.0;
  
  // Authentication check
  static bool isAuthenticated() => Preferences.getString(Keys.token).isNotEmpty;
}
```

### Preferences Pattern
```dart
class Preferences {
  static late SharedPreferences _prefs;
  
  static Future<void> instance async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static String getString(String key) => _prefs.getString(key) ?? '';
  static bool getBool(String key) => _prefs.getBool(key) ?? false;
  static Future<bool> setString(String key, String value) => _prefs.setString(key, value);
}
```

### GetFolo Utility
```dart
class GetFolo {
  // User management
  static User user() => User.fromJson(jsonDecode(Preferences.getString(Keys.user)));
  
  // Snackbar utilities
  static void successSnackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(content),
        backgroundColor: Colors.green,
      ),
    );
  }
  
  static void errorSnackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(content),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

---

## Widget Standards

### Custom Widget Pattern
```dart
class CustomWidget extends StatefulWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool isEnabled;
  
  const CustomWidget({
    super.key,
    required this.title,
    this.onPressed,
    this.isEnabled = true,
  });
  
  @override
  State<CustomWidget> createState() => _CustomWidgetState();
}
```

### Widget Guidelines
- **Required Parameters**: Use `required` for mandatory parameters
- **Optional Parameters**: Provide sensible defaults
- **Key Parameter**: Always include `super.key`
- **Null Safety**: Use null-aware operators consistently

### Common Widgets

#### FoloButton
```dart
FoloButton(
  child: const Text('Button Text'),
  onPressed: isEnabled ? _handlePress : null,
)
```

#### FoloLoader
```dart
// Use for loading states
const FoloLoader()
```

#### Device-Responsive Spacing
```dart
// Use Device utility for consistent spacing
SizedBox(height: Device.margin(context))
SizedBox(width: Device.margin(context) * 2)
EdgeInsets.all(Device.margin(context))
```

---

## Routing with Get

### Route Declaration
```dart
class AppRouter {
  static const signInPageRoute = '/sign-in';
  static const homePageRoute = '/home';
  static const bridgeSignUpPageRoute = '/bridge-sign-up';
}
```

### Navigation Pattern
```dart
// Simple navigation
Get.toNamed(AppRouter.homePageRoute);

// Navigation with parameters
Get.toNamed(AppRouter.enterAmountPageRoute, parameters: {
  Keys.walletId: walletId.toString(),
  Keys.name: name,
  Keys.phoneNumber: phoneNumber,
});

// Replace all routes
Get.offAllNamed(AppRouter.homePageRoute);

// Go back
Get.back();
```

### Route Generation
```dart
Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');
  final queryParams = uriData.queryParameters;
  
  switch (uriData.path) {
    case AppRouter.homePageRoute:
      return _getPageRoute(const HomePage(), settings);
    case AppRouter.enterAmountPageRoute:
      final walletId = queryParams[Keys.walletId];
      return _getPageRoute(
        EnterAmountPage(walletId: Helper.toInt(walletId)),
        settings,
      );
    default:
      return generateRoute(const RouteSettings(name: AppRouter.introPageRoute));
  }
}
```

---

## UI/UX Style Guidelines

### Color Scheme
```dart
// Primary colors
const Color kPrimaryLight = Color(0xFF6366F1); // Main brand color
const Color kPrimaryDark = Color(0xFF4F46E5);

// Text colors
const Color kTextPrimary = Color(0xFF0F172A);
const Color kTextSecondary = Color(0xFF64748B);
const Color kTextTertiary = Color(0xFF94A3B8);
```

### Typography Pattern
```dart
// Headings
style: theme.textTheme.headlineMedium?.copyWith(
  fontWeight: FontWeight.bold,
  color: theme.colorScheme.onSurface,
)

// Body text
style: theme.textTheme.bodyLarge?.copyWith(
  color: theme.colorScheme.onSurface.withOpacity(0.7),
  height: 1.5,
)

// Button text
style: const TextStyle(
  fontSize: 16, 
  fontWeight: FontWeight.w600
)
```

### Layout Patterns

#### Material Design 3 Structure
```dart
Scaffold(
  backgroundColor: theme.colorScheme.surface,
  body: SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroSection(),
          SizedBox(height: Device.grid(context) * 1.5),
          _buildContentSection(),
        ],
      ),
    ),
  ),
  bottomNavigationBar: _buildBottomSection(),
)
```

#### Container Styling
```dart
Container(
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    color: kPrimaryLight.withOpacity(0.1),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: kPrimaryLight.withOpacity(0.3)),
  ),
  child: content,
)
```

#### Input Field Styling
```dart
FormBuilderTextField(
  name: 'fieldName',
  decoration: InputDecoration(
    labelText: 'Label',
    hintText: 'Hint text',
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: theme.colorScheme.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: kPrimaryLight, width: 2),
    ),
    filled: true,
    fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  ),
  validator: FormBuilderValidators.required(),
)
```

### Animation Standards
```dart
// Page transitions
widget.pageController.nextPage(
  duration: const Duration(milliseconds: 400),
  curve: Curves.easeInOut,
);

// Fade animations
AnimationController _animationController = AnimationController(
  duration: const Duration(milliseconds: 800),
  vsync: this,
);

FadeTransition(
  opacity: _fadeAnimation,
  child: child,
)
```

---

## API Integration

### Request Structure
```dart
// POST request with authentication
final response = await _client.post(
  Endpoint.endpoint,
  data: {
    "field1": value1,
    "field2": value2,
  },
);
```

### Response Handling
```dart
if (response.statusCode == 200 || response.statusCode == 201) {
  final data = response.data;
  return Model.fromJson(data);
} else {
  throw ApiException('Request failed');
}
```

### Model Pattern
```dart
@JsonSerializable()
class User {
  final String id;
  final String email;
  final String mobile;
  
  const User({
    required this.id,
    required this.email,
    required this.mobile,
  });
  
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
```

---

## Error Handling

### Exception Hierarchy
```dart
class ApiException implements Exception {
  final String message;
  ApiException(String? message) : message = message ?? 'Something went wrong!';
  
  @override
  String toString() => message;
}
```

### Error Display Pattern
```dart
// In BLoC listener
if (state is ErrorState) {
  GetFolo.errorSnackBar(context, content: state.message);
}

// In UI
try {
  await operation();
} catch (e) {
  GetFolo.errorSnackBar(context, content: 'Operation failed');
}
```

---

## Platform-Specific Implementation

### Conditional Imports Pattern
```dart
// lib/widgets/platform_feature/platform_feature.dart
export 'feature_stub.dart'
    if (dart.library.io) 'feature_mobile.dart'
    if (dart.library.html) 'feature_web.dart';
```

### Platform Detection
```dart
// In utilities
static String getPlatform() {
  if (kIsWeb) return Keys.web;
  if (Platform.isAndroid) return Keys.android;
  if (Platform.isIOS) return Keys.ios;
  return Keys.unknown;
}
```

### Platform-Specific Implementation
```dart
// Stub implementation
abstract class PlatformFeature {
  static Widget create({required Map<String, dynamic> params}) {
    throw UnsupportedError('Platform feature not supported');
  }
}

// Mobile implementation
class PlatformFeature {
  static Widget create({required Map<String, dynamic> params}) {
    return MobileFeatureWidget(params: params);
  }
}

// Web implementation  
class PlatformFeature {
  static Widget create({required Map<String, dynamic> params}) {
    return WebFeatureWidget(params: params);
  }
}
```

---

## File Structure

```
lib/
├─ app_router.dart                 # Central routing configuration
├─ main.dart                       # App entry point
├─ config/                         # App configuration
│  ├─ colors.dart                  # Color constants
│  ├─ constants.dart              # App constants
│  ├─ endpoint.dart               # API endpoints
│  ├─ keys.dart                   # String keys and constants
│  └─ theme.dart                  # App theme configuration
├─ constants/                      # Static data
│  └─ countries.dart              # Country data
├─ layout/                         # Layout utilities
│  ├─ device.dart                 # Device-specific utilities
│  └─ responsive_builder.dart     # Responsive layout helpers
├─ models/                         # Data models
│  ├─ user.dart                   # User model
│  ├─ api_exception.dart          # Exception models
│  └─ *.g.dart                    # Generated model files
├─ pages/                          # UI screens
│  ├─ auth/                       # Authentication screens
│  │  ├─ signin.dart
│  │  ├─ signup/                  # Multi-step signup
│  │  └─ bridge_signup/           # International signup
│  ├─ home/                       # Main app screens
│  └─ payment/                    # Payment-related screens
├─ reactive/                       # State management
│  ├─ blocs/                      # BLoC implementations
│  │  ├─ auth/                    # Authentication BLoC
│  │  ├─ user/                    # User management BLoC
│  │  └─ wallet/                  # Wallet BLoC
│  └─ providers/                  # Provider-based state (if any)
├─ services/                       # Data layer
│  ├─ api_client.dart             # HTTP client setup
│  ├─ auth_service.dart           # Authentication API
│  ├─ user_service.dart           # User management API
│  └─ bridge_service.dart         # Bridge integration API
├─ utilities/                      # Helper functions
│  ├─ helper.dart                 # General utilities
│  ├─ preferences.dart            # SharedPreferences wrapper
│  └─ get_folo.dart               # App-specific utilities
└─ widgets/                        # Reusable widgets
   ├─ folo_button.dart            # Custom button
   ├─ folo_search_field.dart      # Search input
   ├─ custom_otp_field.dart       # OTP input
   ├─ platform_webview/           # Platform-specific webview
   └─ custom_fields/              # Form field widgets
```

---

## Best Practices Summary

### Code Style
- Use meaningful variable and function names
- Follow Dart naming conventions (camelCase for variables, PascalCase for classes)
- Add proper documentation for public APIs
- Use const constructors where possible
- Implement proper null safety

### Architecture
- Keep UI logic separate from business logic
- Use BLoC for complex state management
- Implement services for API communication
- Utilize utilities for shared functionality
- Follow single responsibility principle

### UI/UX
- Maintain consistent spacing using Device utilities
- Use theme colors instead of hardcoded values
- Implement proper loading states
- Provide clear error messages
- Follow Material Design 3 guidelines

### Performance
- Use const widgets where possible
- Implement proper image caching
- Avoid rebuilding widgets unnecessarily
- Use ListView.builder for large lists
- Implement proper memory management

### Testing
- Write unit tests for services and utilities
- Test BLoC state transitions
- Implement widget tests for critical UI components
- Use integration tests for complete user flows

---

## Development Workflow

1. **Feature Planning**: Define requirements and user stories
2. **API Design**: Design service layer and data models
3. **BLoC Implementation**: Create events, states, and business logic
4. **UI Development**: Build responsive and accessible UI
5. **Testing**: Write comprehensive tests
6. **Code Review**: Ensure adherence to standards
7. **Documentation**: Update relevant documentation

This documentation serves as the single source of truth for development standards in the FoloMoney Flutter application. All team members should follow these guidelines to ensure consistency, maintainability, and scalability of the codebase. 