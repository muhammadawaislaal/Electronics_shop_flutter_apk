# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build and Development Commands

```bash
# Install dependencies
flutter pub get

# Run the app (pick a target)
flutter run -d windows
flutter run -d chrome
flutter run -d <android-device-id>

# Analyze code for issues (must be clean before considering a change done)
flutter analyze

# Format code
dart format .

# Run tests
flutter test   # only a default smoke test exists (test/widget_test.dart) — no feature-level coverage

# Build
flutter build apk --debug     # Android debug APK, for sideloading/testing
flutter build apk --release   # Android release APK
flutter build ios --release   # iOS

# Clean build (when facing issues)
flutter clean && flutter pub get
```

`flutter doctor` on this machine shows Android toolchain and Visual Studio (Windows desktop) checks failing due to a missing `cmdline-tools` component and missing VS C++ workload respectively — this does **not** block `flutter build apk`, since the Android SDK's `platforms`/`build-tools` are already present. If an APK build fails with a Java heap error, raise `org.gradle.jvmargs` in `android/gradle.properties` (currently `-Xmx4096m`). If it fails on `checkDebugAarMetadata` demanding a newer Android Gradle Plugin, bump the `com.android.application` version in `android/settings.gradle.kts` (currently `8.9.1`) — Gradle wrapper is already on `8.12`, which supports AGP up to ~8.11.

## Backend: Supabase

This app is backed by Supabase (Postgres + Auth + Storage + Realtime). A Supabase MCP server is configured for this project (project ref `jbhipygbbwqbdgvurdou`) — **use it** (`list_tables`, `apply_migration`, `execute_sql`, `get_advisors`, `get_logs`) for any schema change, data inspection, or debugging instead of guessing at DB/auth state. `get_logs(service: "auth")` is particularly useful for diagnosing signup/login failures — Supabase's actual rejection reason (e.g. an email-domain restriction) often isn't visible from the Flutter-side error alone.

### Schema (4 tables, all RLS-enabled)

- **`profiles`** — `id` (= `auth.users.id`), `role` (`'owner'` | `'customer'`), `full_name`, `phone`. Auto-created by the `handle_new_user()` trigger on signup, which reads `role` only from `raw_user_meta_data` — client code can never grant itself `owner` this way.
- **`products`** — `name`, `description`, `price`, `image_url`, `category`, `stock_quantity`, `is_active`.
- **`orders`** — `customer_id`, `status` (`'pending'` | `'confirmed'` | `'cancelled'`), `total`. In the realtime publication.
- **`order_items`** — `order_id`, `product_id`, `quantity`, `unit_price`.

RLS policies key off a `public.is_owner()` `SECURITY DEFINER` helper: customers can read active products and their own orders/profile; owners can read/write everything. **Owner accounts are seeded directly in Supabase, never through public signup** — the app's signup flow always creates `role = 'customer'`.

### Storage

A public `product-images` bucket holds owner-uploaded product photos. RLS on `storage.objects`: anyone can read (bucket is public), only `is_owner()` can insert/update/delete. `ProductRepository.uploadProductImage()` uploads to a randomly-generated filename and returns the public URL — there's no per-product path convention, so orphaned files aren't cleaned up on product delete/replace.

### Flutter-side wiring

- `lib/core/config/env.dart` — Supabase URL + publishable key (compiled in; safe since access is enforced by RLS, not key secrecy).
- `lib/core/config/remote_images.dart` — stock-photo URLs (Unsplash) used for splash/auth-screen branding backgrounds. Swap these constants to rebrand imagery.
- `lib/core/services/supabase_client.dart` — `initSupabase()`, called once in `main()` before `runApp`.
- `lib/core/services/{product_repository,order_repository}.dart` — all Supabase table/storage access goes through these repositories, not raw `supabase.from(...)` calls scattered in widgets.
- `lib/core/models/` — typed models (`Product`, `Order`, `OrderItem`, `OrderStatus`, `UserProfile`, `UserRole`) that mirror the schema.
- `lib/core/widgets/product_image.dart` — the only place that should render a product photo. Shows `image_url` via `CachedNetworkImage` when set, falls back to a category-derived emoji (`Product.emoji`) otherwise. Always use this instead of ad-hoc `Image.network`/`Text(emoji)` so upload failures degrade gracefully.
- Realtime is used via `.stream()` (see `OrderRepository.watchMyOrders`/`watchOrder`/`watchAllOrders`) rather than manual channel subscriptions — order status changes made by the owner reflect live in the customer's UI with no manual refresh, and vice versa for new orders on the owner's queue.

## Architecture Overview

Flutter app using **Provider** for state management with a feature-based structure (`lib/features/<name>/presentation/{providers,screens,widgets}`).

### Project Structure

```
lib/
├── main.dart                    # App entry, MultiProvider setup, Supabase init, SharedPreferences
├── core/
│   ├── config/                  # env.dart (Supabase URL/key), remote_images.dart (branding photo URLs)
│   ├── models/                  # Typed data models mirroring the DB schema
│   ├── services/                # supabase_client.dart, product_repository.dart, order_repository.dart
│   ├── theme/                   # Design system constants
│   │   ├── app_colors.dart      # Color palette (green theme)
│   │   ├── app_spacing.dart     # Spacing/sizing constants
│   │   ├── app_decorations.dart # BoxDecoration presets
│   │   └── app_text_styles.dart # Typography
│   └── widgets/                 # Reusable components (CustomAppBar, CustomButton, ProductImage)
└── features/
    ├── splash/                  # Startup screen: restores session, routes by role
    ├── onboarding/               # 3-screen intro flow (first run only)
    ├── auth/                     # Role selection ("WelcomeScreen"), Login, Signup, AuthProvider
    ├── home/                     # Customer-facing screens and providers
    └── owner/                    # Owner-facing dashboard: Products + Orders management
```

### Role-based navigation flow

`SplashScreen` → (first run only) onboarding → **role selection** (`WelcomeScreen` — despite the name, this is now the "Login as Owner / Login as Customer" screen, not generic branding) → `LoginScreen(role: ...)` → the matching dashboard.

- `LoginScreen` takes a required `role` and rejects login if the account's actual `profiles.role` doesn't match the tab the user picked (e.g. a customer can't log in via the Owner tab).
- `SignupScreen` is customer-only; there is no owner signup UI anywhere in the app. If Supabase's "Confirm email" setting is on, `AuthProvider.signUpCustomer` returns `null` (no session yet) rather than faking a logged-in state — the signup screen sends the user to check their email instead of Home in that case.
- `AuthProvider` (`features/auth/presentation/providers/auth_provider.dart`) wraps `supabase.auth`, exposes `currentRole`/`profile`, and includes `updateEmail`/`updatePassword` for account settings.
- If a session already exists on startup, `SplashScreen` skips role selection and routes straight to `HomeScreen` (customer) or `OwnerDashboardScreen` (owner).
- Sign-out (in both `ProfileScreen` and `OwnerDashboardScreen`) must call `AuthProvider.signOut()`, not just navigate away — navigating away alone leaves the Supabase session alive.

### Owner dashboard (`lib/features/owner/`)

`OwnerDashboardScreen` is a `CurvedNavigationBar` shell (mirrors the customer `HomeScreen` pattern) with two tabs:
- **`OwnerProductsScreen`** — every product (active + inactive), with add/edit/delete/activate-toggle. `ProductFormScreen` handles both add and edit through one form, including the image picker/upload flow (`image_picker` → `ProductRepository.uploadProductImage` → Supabase Storage).
- **`OwnerOrdersScreen`** — every order, live (`watchAllOrders()`), filterable by status, resolves `customer_id` → display name via `OrderRepository.fetchCustomerDirectory()` (orders don't carry a name, and the realtime `.stream()` can't do joins). Tapping an order opens `OwnerOrderDetailScreen`, which has Confirm/Cancel actions (`updateOrderStatus`).

### State Management (Provider)

Registered in `main.dart` via `MultiProvider`:

- **AuthProvider**: Supabase auth/session state + role
- **CartProvider** (`features/home/presentation/providers/cart_provider.dart`): Cart items keyed by product `id` (not name); `addItem(item, {quantity})` dedupes by id. Items added to the cart must carry a real Supabase product `id` — screens still on static mock data (see below) cannot be added to cart.
- **FavoritesProvider**: Favorite products list, in-memory only — not persisted, not backed by Supabase, and not actually used by `FavoritesScreen` (which has its own separate hardcoded list). These are two disconnected implementations; don't assume wiring one fixes the other.
- **OnboardingProvider**: Tracks onboarding page state, persists completion to `SharedPreferences`

Usage pattern:
```dart
// Read once (in callbacks)
context.read<CartProvider>().addItem(product, quantity: 2);

// Watch for rebuilds (in build methods)
final total = context.watch<CartProvider>().totalPrice;
```

### What's real vs. still mock data

Real (Supabase-backed): Home product listing, Search/Search Results, Cart → Checkout → order placement, My Orders, Order Detail (all with realtime status), Profile (real name/email, real sign-out), and the full owner dashboard (products + orders).

Still static mock data, each reachable from live navigation (Home tabs / Profile menu / Checkout), **not** dead code:
- `AllItemsScreen`, `CategoryItemsScreen`, `FavoritesScreen`, `MyAddressesScreen`, `AboutMeScreen` (prefills a fake "Jhon Wick" identity instead of the real profile), `NotificationScreen` — all still hardcoded Maps/lists.
- `PaymentScreen` → `OrderConfirmationScreen` is a **second, disconnected fake checkout flow** (reachable via Profile → "Credit Cards") that coexists with the real one (`CartScreen` → `CheckoutScreen` → `OrderSuccessScreen`). Don't confuse the two when working on checkout.
- `CategoriesScreen`'s category tiles only show a SnackBar and never actually navigate to `CategoryItemsScreen` — a pre-existing broken-navigation bug, not by design.
- `HelpSupportScreen`/`PrivacyPolicyScreen` have leftover placeholder contact info (fake phone number, `@saleemgrocer.com` email domain from the app's original pre-rename branding).

A product Map originating from one of the still-mock screens won't have an `id` key, so `ProductDetailsScreen`'s Add to Cart guards against this and shows an error instead of crashing.

### Data shape note

`Product.toLegacyDisplayMap()` converts a typed `Product` into the `Map<String, dynamic>` shape the original UI-kit screens expect (string-formatted `price` like `'$3.99'`, plus a `priceValue` numeric field for math, `imageUrl` passthrough, plus `emoji` derived from `category`). This exists so the pre-existing card/detail widgets didn't need rewriting when they were switched from mock data to Supabase — prefer extending this mapping over reshaping the widgets when adding fields. Any widget rendering a product photo should go through `ProductImage`, not read `emoji`/`imageUrl` directly.

### Theme System

Use constants from `core/theme/` instead of hardcoded values:
```dart
color: AppColors.buttonPrimary,          // not Color(0xFF4CAF50)
padding: EdgeInsets.all(AppSpacing.lg),  // not EdgeInsets.all(16)
```

Note: `AppColors.primary` is `#4CAF50`, but `main.dart` and several screens hardcode `#2ECC71` directly instead — an existing inconsistency, not a typo to "fix" incidentally.

### Branding

App/store name is **"Momin Store"** (renamed from the original UI-kit's "Saleem Grocer/Grocery" — a couple of leftover instances of the old name may still surface in less-visited static-text screens; grep for `Saleem` before assuming it's fully gone). Default customer location label is **"Kohat, Pakistan"** (`home_screen.dart`'s `HomeHeader`), not the UI-kit's original "Lahore, Pakistan".

### Package Name

The Dart package is named `groccery` (note the spelling). Imports use:
```dart
import 'package:groccery/core/theme/app_colors.dart';
```
