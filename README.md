# Grocery App - Flutter UI Kit

A premium, production-ready Flutter UI Kit for building modern grocery shopping mobile applications.

![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-blue)
![Dart](https://img.shields.io/badge/Dart-3.8.1+-blue)
![Platforms](https://img.shields.io/badge/Platforms-iOS%20%7C%20Android%20%7C%20Web%20%7C%20Desktop-green)
![License](https://img.shields.io/badge/License-Envato-orange)

---

## Overview

Grocery App is a complete Flutter UI template featuring 20+ beautifully designed screens for building grocery shopping applications. Built with clean architecture, Provider state management, and modern design principles.

### Key Features

- **20+ Premium Screens** - Complete shopping experience
- **Cross-Platform** - iOS, Android, Web, macOS, Windows, Linux
- **Clean Architecture** - Feature-based project structure
- **State Management** - Provider pattern implementation
- **Easy Customization** - Centralized theme system
- **Production Ready** - Well-documented, tested code

---

## Screens Included

| Category | Screens |
|----------|---------|
| Onboarding | 3 screens (Welcome flow) |
| Authentication | 3 screens (Login, Signup, Welcome) |
| Home & Browsing | 6 screens (Home, Categories, Search, Products) |
| Cart & Checkout | 5 screens (Cart, Checkout, Payment, Success) |
| Profile & Settings | 6 screens (Profile, Orders, Addresses, Support) |

---

## Quick Start

### Prerequisites

- Flutter SDK 3.8.1 or higher
- Dart SDK 3.8.1 or higher
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

```bash
# 1. Navigate to project directory
cd grocery-app

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Build for Production

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

---

## Project Structure

```
lib/
├── core/                    # Theme & shared widgets
│   ├── theme/              # Colors, spacing, decorations
│   └── widgets/            # Reusable components
│
├── features/               # Feature modules
│   ├── onboarding/        # Onboarding flow
│   ├── auth/              # Authentication
│   └── home/              # Main app features
│
└── main.dart              # App entry point
```

---

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| provider | 6.1.1 | State management |
| google_fonts | 6.1.0 | Typography |
| carousel_slider | 5.0.0 | Banner slideshow |
| curved_navigation_bar | 1.0.6 | Bottom navigation |
| shared_preferences | 2.2.2 | Local storage |
| cached_network_image | 3.3.1 | Image caching |

---

## Customization

### Change Primary Color

Edit `lib/core/theme/app_colors.dart`:

```dart
static const Color primary = Color(0xFF4CAF50); // Your color
```

### Change Font

The app uses Google Fonts (Poppins). Modify in text styles or pubspec.yaml.

---

## Documentation

For detailed documentation including:
- Complete installation guide
- Screen-by-screen overview
- State management guide
- Backend integration guide
- Customization instructions

Please refer to **DOCUMENTATION.md** included in this package.

---

## Support

For support and questions, please contact us through Envato Market.

---

## License

Licensed under Envato Market Regular/Extended License.

---

**Version:** 1.0.0
**Flutter:** 3.8.1+
**Last Updated:** December 2024
