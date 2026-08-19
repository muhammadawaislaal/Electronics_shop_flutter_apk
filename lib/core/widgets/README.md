# Reusable Widgets - Urdu Guide

## CustomAppBar - iOS Style Back Button

Har screen mein consistent AppBar ke liye:

```dart
import 'package:groccery/core/widgets/custom_app_bar.dart';

// Simple usage
appBar: const CustomAppBar(
  title: 'Screen Title',
),

// With custom back action
appBar: CustomAppBar(
  title: 'Screen Title',
  onBackPressed: () {
    // Custom back action
  },
),

// With actions (like cart icon)
appBar: CustomAppBar(
  title: 'Screen Title',
  actions: [
    IconButton(
      icon: Icon(Icons.shopping_cart),
      onPressed: () {},
    ),
  ],
),
```

## CustomButton - Green Gradient Button

Har jagah consistent green button ke liye:

```dart
import 'package:groccery/core/widgets/custom_button.dart';

// Full width button
CustomButton(
  text: 'Next',
  onPressed: () {
    // Button action
  },
),

// Outlined button (border only)
CustomButton(
  text: 'Cancel',
  onPressed: () {},
  isOutlined: true,
),

// Custom width
CustomButton(
  text: 'Submit',
  onPressed: () {},
  isFullWidth: false,
),
```

## AppColors - Green Theme

Button colors ab green hain:

```dart
import 'package:groccery/core/theme/app_colors.dart';

// Primary green colors
AppColors.buttonPrimary        // #4CAF50 - Main green
AppColors.buttonPrimaryLight   // #66BB6A - Light green

// Other colors
AppColors.primary              // Green
AppColors.textPrimary          // Black text
AppColors.textSecondary        // Grey text
AppColors.background           // Light grey background
```

## Kaise Use Karein

### 1. Payment Screen Example
```dart
// AppBar with iOS back button
appBar: const CustomAppBar(
  title: 'Payment',
),

// Green button
CustomButton(
  text: 'Make a Payment',
  onPressed: _handlePayment,
),
```

### 2. Shipping Address Screen Example
```dart
// AppBar
appBar: const CustomAppBar(
  title: 'Shipping Address',
),

// Button
CustomButton(
  text: 'Next',
  onPressed: _handleNext,
),
```

## Features

✅ **iOS Style Back Button** - Arrow back iOS style
✅ **Green Gradient Buttons** - Consistent green theme
✅ **Reusable Components** - Ek baar likho, har jagah use karo
✅ **Centralized Colors** - Sab colors ek jagah
✅ **Easy to Customize** - Parameters se customize karo

## Color Scheme

- **Buttons**: Green (#4CAF50)
- **Text**: Black/Grey
- **Background**: White/Light Grey
- **Cards**: White with shadow
