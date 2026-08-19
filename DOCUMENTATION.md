# Grocery App - Flutter UI Kit

## Complete Documentation for Envato Market

---

## Table of Contents

1. [Product Overview](#product-overview)
2. [Features](#features)
3. [Requirements](#requirements)
4. [Installation](#installation)
5. [Project Structure](#project-structure)
6. [Screens Overview](#screens-overview)
7. [State Management](#state-management)
8. [Theme Customization](#theme-customization)
9. [Backend Integration Guide](#backend-integration-guide)
10. [Support](#support)
11. [Changelog](#changelog)

---

## Product Overview

**Grocery App** is a premium Flutter UI Kit for building modern grocery shopping mobile applications. Built with clean architecture and best practices, this template provides a complete shopping experience with 20+ beautifully designed screens.

### Key Highlights

- **Cross-Platform**: Works on iOS, Android, Web, macOS, Windows, and Linux
- **Modern Design**: Clean, minimalist UI with smooth animations
- **Production Ready**: Well-structured, documented, and tested code
- **Easy Customization**: Centralized theme system for quick branding changes
- **State Management**: Provider pattern for scalable state management
- **No Backend Required**: Works as a standalone UI kit, ready for API integration

### Technology Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| Flutter | 3.8.1+ | Cross-platform framework |
| Dart | 3.8.1+ | Programming language |
| Provider | 6.1.1 | State management |
| Shared Preferences | 2.2.2 | Local storage |
| Google Fonts | 6.1.0 | Typography |
| Carousel Slider | 5.0.0 | Banner slideshow |
| Curved Navigation Bar | 1.0.6 | Bottom navigation |

---

## Features

### User Authentication
- Welcome Screen with social login options
- Login Screen with email/password
- Signup Screen with form validation
- Remember me functionality

### Onboarding Flow
- 3-step interactive onboarding
- Progress indicators
- Skip functionality
- Location selection

### Home & Browsing
- Featured banners with auto-scroll
- Category grid view
- Popular products section
- Search functionality
- Product filtering

### Product Features
- Detailed product view
- Product images with hero animation
- Price display (original & discounted)
- Add to cart functionality
- Add to favorites

### Shopping Cart
- Cart item management
- Quantity adjustment (+/-)
- Remove items with swipe
- Price calculation
- Delivery fee display
- Checkout navigation

### Favorites
- Save favorite products
- Grid view display
- Quick add to cart
- Remove from favorites

### Checkout Flow
- Address management
- Add new address
- Payment method selection
- Order summary
- Order confirmation
- Success animation

### User Profile
- Profile information display
- My Orders section
- My Addresses
- Help & Support
- Privacy Policy
- About Us
- Logout functionality

### Order Management
- Order history list
- Order detail view
- Order status tracking
- Progress stepper UI

---

## Requirements

### Development Environment

| Requirement | Minimum Version |
|-------------|-----------------|
| Flutter SDK | 3.8.1 or higher |
| Dart SDK | 3.8.1 or higher |
| Android Studio | Latest stable |
| Xcode (macOS) | 14.0 or higher |
| VS Code | Latest stable |

### Target Platforms

| Platform | Minimum Version |
|----------|-----------------|
| Android | API 21 (Android 5.0) |
| iOS | iOS 12.0 |
| Web | Modern browsers |
| macOS | 10.14 or higher |
| Windows | Windows 10 |
| Linux | Ubuntu 18.04+ |

---

## Installation

### Step 1: Extract Files

Extract the downloaded ZIP file to your preferred location.

### Step 2: Open Project

```bash
cd grocery-app
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Run the App

```bash
# For iOS Simulator
flutter run -d ios

# For Android Emulator
flutter run -d android

# For Chrome (Web)
flutter run -d chrome

# List all available devices
flutter devices
```

### Step 5: Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

---

## Project Structure

```
grocery-app/
├── lib/
│   ├── main.dart                    # App entry point
│   │
│   ├── core/                        # Core utilities & shared code
│   │   ├── theme/
│   │   │   ├── app_colors.dart      # Color constants
│   │   │   ├── app_spacing.dart     # Spacing constants
│   │   │   ├── app_decorations.dart # Decoration styles
│   │   │   └── app_text_styles.dart # Typography styles
│   │   │
│   │   └── widgets/
│   │       ├── custom_app_bar.dart  # Reusable app bar
│   │       └── custom_button.dart   # Reusable button
│   │
│   └── features/                    # Feature modules
│       │
│       ├── onboarding/
│       │   └── presentation/
│       │       ├── providers/
│       │       │   └── onboarding_provider.dart
│       │       ├── screens/
│       │       │   ├── make_your_order_screen.dart
│       │       │   ├── receive_your_order_screen.dart
│       │       │   └── set_location_screen.dart
│       │       └── widgets/
│       │           ├── onboarding_button.dart
│       │           └── progress_indicator_widget.dart
│       │
│       ├── auth/
│       │   └── presentation/
│       │       └── screens/
│       │           ├── welcome_screen.dart
│       │           ├── login_screen.dart
│       │           └── signup_screen.dart
│       │
│       └── home/
│           └── presentation/
│               ├── providers/
│               │   ├── cart_provider.dart
│               │   └── favorites_provider.dart
│               │
│               └── screens/
│                   ├── home_screen.dart
│                   ├── categories_screen.dart
│                   ├── category_items_screen.dart
│                   ├── all_items_screen.dart
│                   ├── product_details_screen.dart
│                   ├── search_screen.dart
│                   ├── search_results_screen.dart
│                   ├── favorites_screen.dart
│                   ├── cart_screen.dart
│                   ├── checkout_screen.dart
│                   ├── payment_screen.dart
│                   ├── order_confirmation_screen.dart
│                   ├── order_success_screen.dart
│                   ├── profile_screen.dart
│                   ├── my_orders_screen.dart
│                   ├── order_detail_screen.dart
│                   ├── my_addresses_screen.dart
│                   ├── add_address_screen.dart
│                   ├── notification_screen.dart
│                   ├── help_support_screen.dart
│                   ├── privacy_policy_screen.dart
│                   └── about_me_screen.dart
│
├── assets/
│   └── images/                      # Image assets
│
├── android/                         # Android configuration
├── ios/                             # iOS configuration
├── web/                             # Web configuration
├── macos/                           # macOS configuration
├── windows/                         # Windows configuration
├── linux/                           # Linux configuration
│
├── test/                            # Unit & widget tests
├── pubspec.yaml                     # Dependencies
└── README.md                        # Project readme
```

---

## Screens Overview

### Onboarding Screens (3)

| Screen | File | Description |
|--------|------|-------------|
| Make Your Order | `make_your_order_screen.dart` | First onboarding step |
| Receive Your Order | `receive_your_order_screen.dart` | Second onboarding step |
| Set Location | `set_location_screen.dart` | Third onboarding step |

### Authentication Screens (3)

| Screen | File | Description |
|--------|------|-------------|
| Welcome | `welcome_screen.dart` | Welcome with social options |
| Login | `login_screen.dart` | Email/password login |
| Signup | `signup_screen.dart` | New user registration |

### Main App Screens (17)

| Screen | File | Description |
|--------|------|-------------|
| Home | `home_screen.dart` | Main dashboard with banners |
| Categories | `categories_screen.dart` | All categories grid |
| Category Items | `category_items_screen.dart` | Products by category |
| All Items | `all_items_screen.dart` | Complete product listing |
| Product Details | `product_details_screen.dart` | Single product view |
| Search | `search_screen.dart` | Search interface |
| Search Results | `search_results_screen.dart` | Search results display |
| Favorites | `favorites_screen.dart` | Saved products |
| Cart | `cart_screen.dart` | Shopping cart |
| Checkout | `checkout_screen.dart` | Checkout flow |
| Payment | `payment_screen.dart` | Payment selection |
| Order Confirmation | `order_confirmation_screen.dart` | Order review |
| Order Success | `order_success_screen.dart` | Success animation |
| Profile | `profile_screen.dart` | User profile |
| My Orders | `my_orders_screen.dart` | Order history |
| Order Detail | `order_detail_screen.dart` | Single order view |
| My Addresses | `my_addresses_screen.dart` | Saved addresses |
| Add Address | `add_address_screen.dart` | New address form |
| Notifications | `notification_screen.dart` | Notification list |
| Help & Support | `help_support_screen.dart` | FAQ & support |
| Privacy Policy | `privacy_policy_screen.dart` | Privacy information |
| About | `about_me_screen.dart` | App information |

---

## State Management

This project uses **Provider** for state management, following Flutter's recommended approach.

### Available Providers

#### 1. CartProvider

Manages shopping cart functionality.

```dart
// Access cart provider
final cart = Provider.of<CartProvider>(context);
// Or using context extension
final cart = context.watch<CartProvider>();

// Add item to cart
cart.addItem({
  'name': 'Apple',
  'price': 2.99,
  'emoji': '🍎',
});

// Remove item
cart.removeItem(index);

// Update quantity
cart.increaseQuantity(index);
cart.decreaseQuantity(index);

// Get totals
double subtotal = cart.subtotal;
double total = cart.totalPrice;
int count = cart.itemCount;

// Clear cart
cart.clearCart();
```

#### 2. FavoritesProvider

Manages favorites functionality.

```dart
// Access favorites provider
final favorites = context.watch<FavoritesProvider>();

// Add to favorites
favorites.addToFavorites(product);

// Remove from favorites
favorites.removeFromFavorites(index);

// Check if product is favorite
bool isFav = favorites.isFavorite(productName);

// Get all favorites
List items = favorites.favoriteItems;
```

#### 3. OnboardingProvider

Manages onboarding state.

```dart
// Access provider
final onboarding = context.watch<OnboardingProvider>();

// Check completion status
bool completed = onboarding.isOnboardingCompleted;

// Mark as complete
onboarding.completeOnboarding();
```

### Provider Setup (main.dart)

```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
```

---

## Theme Customization

### Changing Primary Color

Edit `lib/core/theme/app_colors.dart`:

```dart
class AppColors {
  // Change these values to customize the theme
  static const Color primary = Color(0xFF4CAF50);      // Main green
  static const Color primaryLight = Color(0xFF66BB6A); // Light green
  static const Color primaryDark = Color(0xFF388E3C);  // Dark green

  // Update gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF4CAF50),  // Start color
      Color(0xFF66BB6A),  // End color
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
```

### Changing Spacing

Edit `lib/core/theme/app_spacing.dart`:

```dart
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
}
```

### Changing Border Radius

Edit `lib/core/theme/app_decorations.dart`:

```dart
class AppDecorations {
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
}
```

### Changing Fonts

The app uses Google Fonts (Poppins). To change:

1. Update `pubspec.yaml` if using local fonts
2. Or modify text styles to use different Google Font:

```dart
// In any screen or app_text_styles.dart
TextStyle(
  fontFamily: 'Poppins',  // Change to your font
  fontSize: 16,
  fontWeight: FontWeight.w500,
)
```

---

## Backend Integration Guide

### API Integration Points

#### 1. Authentication

File: `lib/features/auth/presentation/screens/login_screen.dart`

```dart
// Replace this mock function with your API call
Future<void> _handleLogin() async {
  final email = _emailController.text;
  final password = _passwordController.text;

  // TODO: Replace with your API
  // final response = await AuthService.login(email, password);

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const HomeScreen()),
  );
}
```

#### 2. Products API

File: `lib/features/home/presentation/screens/home_screen.dart`

```dart
// Replace static data with API call
// Current static data location:
static const List<Map<String, dynamic>> _allDrinks = [...];

// TODO: Implement
Future<List<Product>> fetchProducts() async {
  final response = await http.get(Uri.parse('YOUR_API/products'));
  return Product.fromJsonList(response.body);
}
```

#### 3. Cart Sync

File: `lib/features/home/presentation/providers/cart_provider.dart`

```dart
// Add API sync in addItem method
void addItem(Map<String, dynamic> item) async {
  _cartItems.add({...item, 'quantity': 1});
  notifyListeners();

  // TODO: Sync with backend
  // await CartService.addItem(item);
}
```

#### 4. Order Placement

File: `lib/features/home/presentation/screens/order_confirmation_screen.dart`

```dart
// Replace with actual order API
Future<void> _placeOrder() async {
  // TODO: Call your order API
  // final order = await OrderService.createOrder(cart, address, payment);

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
  );
}
```

### Recommended Backend Services

- **Firebase** - Authentication, Firestore, Cloud Functions
- **Supabase** - PostgreSQL, Auth, Realtime
- **Node.js + Express** - Custom REST API
- **Laravel** - PHP REST API
- **Django** - Python REST API

---

## Support

### Getting Help

If you encounter any issues or have questions:

1. **Documentation**: Read this documentation thoroughly
2. **Code Comments**: Check inline comments in the code
3. **Email Support**: Contact us at your-email@example.com

### Common Issues

#### Issue: Flutter SDK not found
**Solution**: Ensure Flutter is installed and added to PATH
```bash
flutter doctor
```

#### Issue: Dependencies not installing
**Solution**: Clean and reinstall
```bash
flutter clean
flutter pub get
```

#### Issue: iOS build fails
**Solution**: Update CocoaPods
```bash
cd ios
pod install --repo-update
cd ..
flutter run
```

#### Issue: Android build fails
**Solution**: Check Android SDK and Gradle
```bash
flutter doctor -v
```

---

## Changelog

### Version 1.0.0 (December 2024)

**Initial Release**

- 20+ premium screens
- Complete shopping flow
- Provider state management
- Cross-platform support (iOS, Android, Web, Desktop)
- Clean architecture
- Comprehensive documentation

**Screens Included:**
- Onboarding (3 screens)
- Authentication (3 screens)
- Home & Browsing (6 screens)
- Cart & Checkout (5 screens)
- Profile & Settings (6 screens)

**Features:**
- Product browsing with categories
- Search functionality
- Shopping cart management
- Favorites system
- Order management
- User profile
- Address management

---

## License

This item is licensed under the Envato Regular or Extended License. Please refer to the license terms on Envato Market.

### Regular License
- Use in a single end product
- Free for end users

### Extended License
- Use in a single end product
- End users may be charged

---

## Credits

- **Flutter** - Google's UI toolkit
- **Provider** - State management
- **Google Fonts** - Typography
- **Icons** - Material Design Icons

---

## File Checklist

Included in this package:

- [x] Complete Flutter source code
- [x] All screen implementations
- [x] State management setup
- [x] Theme configuration
- [x] Asset files
- [x] Documentation (this file)
- [x] README.md

---

**Thank you for purchasing Grocery App Flutter UI Kit!**

For updates and more products, visit our profile on Envato Market.

---

*Document Version: 1.0.0*
*Last Updated: December 2024*
