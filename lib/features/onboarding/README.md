# Onboarding Feature

This feature implements a three-screen onboarding flow for the Groccery app.

## Structure

```
lib/features/onboarding/
├── presentation/
│   ├── providers/
│   │   └── onboarding_provider.dart      # State management for onboarding flow
│   ├── screens/
│   │   ├── set_location_screen.dart      # Screen 1: Set Your Location
│   │   ├── make_your_order_screen.dart   # Screen 2: Make Your Order
│   │   └── receive_your_order_screen.dart # Screen 3: Receive Your Order
│   └── widgets/
│       ├── onboarding_button.dart        # Reusable button component
│       └── progress_indicator_widget.dart # Progress indicator (3 segments)
└── README.md
```

## Screens

### 1. SetLocationScreen (Page 1)
- **Image**: `assets/images/onboarding_location.jpg`
- **Title**: "Set Your Location"
- **Description**: "Allow the app to access your current location and choose any thing you want from the store."
- **Controls**: Skip button (top-right), Next button (bottom)
- **Progress**: First segment active

### 2. MakeYourOrderScreen (Page 2)
- **Image**: `assets/images/onboarding_order.jpg`
- **Title**: "Make Your Order"
- **Description**: "Put Anything You Want into Cart and Confirm your order successfully"
- **Controls**: Skip button (top-right), Next button (bottom)
- **Progress**: First two segments active

### 3. ReceiveYourOrderScreen (Page 3 - Final)
- **Image**: `assets/images/onboarding_delivery.jpg`
- **Title**: "Receive Your Order"
- **Description**: "Congratulations! Your order will to at your door as fast we we could"
- **Controls**: Get Started button (bottom)
- **Progress**: All three segments active
- **Action**: Navigates to HomeScreen

## State Management

The feature uses **Provider** for state management:

- **OnboardingProvider**: Manages the current page index (0, 1, or 2)
  - `currentPageIndex`: Current page getter
  - `nextPage()`: Navigate to next screen
  - `skipToEnd()`: Skip to final screen
  - `reset()`: Reset to first screen

## Design System

### Colors
- **Primary Orange**: `#FF6B35` (buttons, accents)
- **Dark Text**: `#2D2D2D` (titles)
- **Gray Text**: `#757575` (descriptions)
- **White**: Background color

### Typography
- **Title**: 28px, Bold
- **Description**: 16px, Regular, 1.5 line height
- **Button**: 16px, Semi-bold (600)

## Required Assets

Place these images in `assets/images/`:
- `onboarding_location.jpg` - Location/map illustration
- `onboarding_order.jpg` - Shopping cart/order illustration
- `onboarding_delivery.jpg` - Delivery/package illustration

## Navigation Flow

```
SetLocationScreen → MakeYourOrderScreen → ReceiveYourOrderScreen → HomeScreen
     (Page 0)              (Page 1)               (Page 2)
```

- **Next Button**: Advances to next screen and updates provider state
- **Skip Button**: Jumps directly to final screen (ReceiveYourOrderScreen)
- **Get Started Button**: Completes onboarding and navigates to HomeScreen

## Usage

The onboarding flow is automatically set as the initial screen in `main.dart`:

```dart
home: const SetLocationScreen(),
```

The app is wrapped with `ChangeNotifierProvider` to provide `OnboardingProvider` throughout the widget tree.
