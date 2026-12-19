# Salon User App (`go_service`)

Flutter + GetX customer application for the Salon Platform. This repository contains **only the User App** (it does not include the Salon Manager App's Owner/Shop or Worker modules).

The app supports two runtime/build modes from a single codebase:

- **Single Salon Mode** (`singleSalon`) — White-label app for one specific salon (default).
- **Multi-Salon Mode** (`multiSalon`) — Marketplace app where users discover and browse multiple salons.

> Source specification: [`SALON_APPS_FLUTTER_DOCS.md`](./SALON_APPS_FLUTTER_DOCS.md)

---

## Table of Contents

1. [App Modes & Build Commands](#1-app-modes--build-commands)
2. [Tech Stack & Packages](#2-tech-stack--packages)
3. [Project Structure](#3-project-structure)
4. [Architecture & How It Works](#4-architecture--how-it-works)
5. [Routing & Navigation](#5-routing--navigation)
6. [Core Infrastructure](#6-core-infrastructure)
7. [Module-Wise Documentation](#7-module-wise-documentation)
8. [Core Flow: Booking, QR Verification & Review](#8-core-flow-booking-qr-verification--review)
9. [Data Models & Enums](#9-data-models--enums)
10. [API Endpoints & Realtime Channels](#10-api-endpoints--realtime-channels)
11. [Permissions & Platform Setup](#11-permissions--platform-setup)
12. [Coding Conventions & Testing](#12-coding-conventions--testing)
13. [Development Roadmap (User App)](#13-development-roadmap-user-app)

---

## 1. App Modes & Build Commands

Controlled via `--dart-define` flags in [`lib/core/config/app_config.dart`](./lib/core/config/app_config.dart) and propagated across repositories via [`SalonContextService`](./lib/services/salon_context_service.dart).

```bash
# Single salon white-label build (default)
flutter run --dart-define=APP_MODE=single --dart-define=SALON_ID=salon_123 --dart-define=BASE_URL=https://api.example.com/v1

# Multi-salon marketplace build
flutter run --dart-define=APP_MODE=multi --dart-define=BASE_URL=https://api.example.com/v1
```

### Behavioural Differences

| Area | Single Salon Mode | Multi-Salon Mode |
| --- | --- | --- |
| Start screen (after auth) | `MainView` with salon storefront Home | `MainView` with marketplace discovery Home |
| `HomeController` bound | `SingleSalonHomeController` | `MultiSalonHomeController` |
| `salonId` source | `AppConfig.fixedSalonId` (default: `salon_default`) | Selected at runtime from `salon_list` / `salon_detail` |
| Branding | Salon theme applied app-wide | Default platform theme; salon theme inside `salon_detail` |
| Cart rule | Locked to the single salon | Locked to one salon; adding a service from another salon prompts to clear cart |
| Bookings tab | That salon's bookings | All bookings, labelled by salon |
| Reviews | Worker + service + salon | Same; salon rating feeds discovery ranking |

Because every repository reads `activeSalonId` from `SalonContextService`, feature screens remain identical across both modes.

---

## 2. Tech Stack & Packages

### Currently Configured in [`pubspec.yaml`](./pubspec.yaml)

| Purpose | Packages |
| --- | --- |
| State, DI & Routing | `get` |
| Networking | `dio` |
| Local & Secure Storage | `get_storage`, `shared_preferences`, `flutter_secure_storage` |
| Location & Geofencing | `geolocator`, `permission_handler` |
| QR Display & Scanning | `qr_flutter`, `mobile_scanner` |
| Images, Icons & UI | `cached_network_image`, `flutter_svg`, `iconsax_plus`, `shimmer`, `cupertino_icons` |
| Utilities | `intl`, `connectivity_plus`, `package_info_plus`, `url_launcher` |

### Planned / Optional Integrations (per docs)

| Purpose | Packages |
| --- | --- |
| Push Notifications | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| Maps & Geocoding | `google_maps_flutter`, `geocoding`, `flutter_polyline_points` |
| Realtime Tracking | `web_socket_channel` (or Firebase Realtime DB / Firestore) |
| Payments | `razorpay_flutter` (or target payment gateway) |
| Media & Animations | `image_picker`, `lottie` |

---

## 3. Project Structure

```text
lib/
├── main.dart                                # Entry point: calls initApp() & mounts GetMaterialApp
│
├── app/
│   ├── init_app.dart                        # Initializes storage, date formatting & permanent services
│   ├── app_routes.dart                      # Named route constants (24 routes)
│   ├── app_pages.dart                       # GetPage registry linking routes, bindings & middleware
│   └── app_middleware.dart                  # AuthMiddleware guard
│
├── base/
│   ├── base_controller.dart                 # BaseController with isLoading, errorMessage & safeCall()
│   ├── base_data_model.dart                 # BaseDataModel JSON contract (toJson)
│   └── base_widget.dart                     # BaseView<T> wrapper around AppScaffold
│
├── components/                              # Shared UI widgets across features
│   ├── app_buttons.dart
│   ├── app_image_view.dart
│   ├── app_logger.dart
│   ├── app_map_view.dart
│   ├── app_qr_scanner.dart
│   ├── app_qr_view.dart
│   ├── app_rating_bar.dart
│   ├── app_scaffold.dart
│   ├── app_snack_bar.dart
│   ├── app_state_widgets.dart               # Loading / error / retry state widgets
│   ├── app_text_fields.dart
│   └── empty_state_widget.dart
│
├── core/
│   ├── config/
│   │   ├── app_config.dart                  # AppMode & --dart-define configuration
│   │   └── app_enums.dart                   # UserRole, Gender, BookingStatus, OrderType, etc.
│   ├── error/
│   │   ├── app_exception.dart               # Network / auth / server exceptions
│   │   └── validation_error_exception.dart
│   ├── localization/
│   │   ├── app_translations.dart            # GetX Translations map
│   │   ├── localization_service.dart        # Locale persistence & switching
│   │   ├── en_us.dart                       # English strings
│   │   └── hi_in.dart                       # Hindi strings
│   ├── network/
│   │   ├── api_constants.dart               # Base URL, timeouts & User App endpoint paths
│   │   ├── api_interceptor.dart             # Headers, debug logging & 401 token refresh
│   │   └── api_services.dart                # Dio wrapper converting errors to AppException
│   ├── style/
│   │   ├── color/app_color.dart             # Color tokens (light & dark)
│   │   └── theme/app_theme.dart             # Material 3 light & dark ThemeData
│   └── utils/
│       ├── app_assets.dart                  # Asset paths & icon definitions
│       ├── app_dimens.dart                  # Spacing, radius & responsive sizing (.dp, .sp)
│       ├── app_validators.dart              # Form validation helpers
│       ├── date_time_utils.dart             # Date/time formatting helpers
│       └── location_utils.dart              # Distance & geofence math
│
├── services/                                # Permanent app-wide GetxService singletons
│   ├── storage_service.dart                 # Typed wrapper over GetStorage
│   ├── session_service.dart                 # Access/refresh tokens (secure storage), user & logout
│   ├── theme_service.dart                   # Light / Dark / System mode persistence
│   ├── salon_context_service.dart           # Active salonId & SalonModel across modes
│   ├── location_service.dart                # GPS permissions, current position & geofence checks
│   ├── firebase_notification_services.dart  # FCM init hook & tap-to-route handler
│   └── app_update_service.dart              # App version check & update prompt
│
└── features/                                # 23 feature-first User App modules
    ├── address/
    ├── arrival_verification/
    ├── auth/
    ├── booking_confirmed/
    ├── booking_summary/
    ├── bookings/
    ├── cart/
    ├── favorites/
    ├── hairstyle_gallery/
    ├── home/
    ├── live_tracking/
    ├── offers_loyalty/
    ├── payment/
    ├── profile/
    ├── review/
    ├── salon_detail/
    ├── salon_list/
    ├── service_completion/
    ├── service_detail/
    ├── service_in_progress/
    ├── services/
    ├── slot_selection/
    └── splash/

test/
├── cart_controller_test.dart
├── location_utils_test.dart
└── widget_test.dart

tool/
└── generate_features.dart                   # Helper script used for scaffolding feature folders
```

### Standard Feature Folder Layout

Each feature follows a consistent MVC-style GetX layout (omitting `models/` or `repository/` only where a feature reuses another module's data):

```text
features/<feature_name>/
├── bindings/<feature>_binding.dart          # Lazy DI registration (fenix: true)
├── controllers/<feature>_controller.dart    # Rx state, validation & business logic
├── models/<feature>_model.dart              # JSON serialization (extends BaseDataModel)
├── repository/<feature>_repository.dart     # API calls via ApiService
├── views/<feature>_view.dart                # UI only (extends BaseView<Controller>)
└── widgets/                                 # Optional feature-specific widgets
```

---

## 4. Architecture & How It Works

### Pattern

Feature-first, MVC-style architecture powered by GetX:

```text
View (UI only)  ──▶  Controller (state + logic)  ──▶  Repository (API mapping)  ──▶  ApiService (Dio)
      ▲                       │
      └────── Obx (Rx) ───────┘
```

| Layer | Responsibility | Must NOT |
| --- | --- | --- |
| **View** | Render UI, react to `Obx` state, invoke controller methods | Call APIs or hold business logic |
| **Controller** | Hold `Rx` state, validate input, call repository inside `safeCall`, navigate | Build widgets or rely on `BuildContext` for logic |
| **Repository** | Fetch/send data via `ApiService` and map JSON to models | Depend on UI or widgets |
| **Model** | Parse JSON (`fromJson`) and serialize (`toJson`) via `BaseDataModel` | Contain UI logic |
| **Service** | App-wide singletons (session, storage, location, theme, notifications) | Depend on a specific screen |

### App Bootstrap & Lifecycle Flow

```text
main()
  └─▶ initApp()
        ├─ WidgetsFlutterBinding.ensureInitialized()
        ├─ initializeDateFormatting()
        ├─ GetStorage.init()
        ├─ Permanent Services (Get.put / Get.putAsync, permanent: true):
        │    ├─ StorageService
        │    ├─ SessionService (loads tokens & profile from secure storage)
        │    ├─ ThemeService
        │    ├─ LocalizationService
        │    ├─ SalonContextService (sets activeSalonId if AppMode.singleSalon)
        │    ├─ ApiService (Dio + ApiInterceptor)
        │    ├─ LocationService
        │    ├─ FirebaseNotificationService
        │    └─ AppUpdateService
        └─▶ runApp(MyApp())
              └─ GetMaterialApp (theme, translations, initialRoute: /splash, getPages)
                    └─▶ SplashView / SplashController
                          ├─ (Planned prod flow: AppUpdateService check → SessionService.isLoggedIn)
                          ├─ Logged in  ──▶ AppRoutes.main (MainView)
                          └─ Logged out ──▶ AppRoutes.login ──▶ AppRoutes.otp ──▶ AppRoutes.main
```

### Dependency Injection Policy

| Dependency Type | Registration | Location | Lifetime |
| --- | --- | --- | --- |
| Core singletons (`StorageService`, `SessionService`, `ThemeService`, `LocalizationService`, `SalonContextService`, `ApiService`, `LocationService`, `FirebaseNotificationService`, `AppUpdateService`) | `Get.put(..., permanent: true)` / `Get.putAsync` | `lib/app/init_app.dart` | Whole app lifetime |
| Feature controllers & repositories | `Get.lazyPut(..., fenix: true)` | `<feature>_binding.dart` | Created on first use, auto-disposed with route, recreated when needed |
| Main tab dependencies | Registered together inside `HomeBinding` | `lib/features/home/bindings/home_binding.dart` | Lives with `MainView` (`Cart`, `Services`, `Bookings`, `OffersLoyalty`, `Profile`) |

### User Journey Flow Across Modules

```text
Splash ─▶ Login ─▶ OTP ─▶ MainView (Bottom Nav)
                            ├─ Home ───── (Multi mode) ──▶ Salon List ─▶ Salon Detail
                            │              └─ Banners / Categories / Hairstyles / Active Booking
                            ├─ Services ─▶ Service Detail ─▶ Cart
                            │                                 ├─ (Home Service) ─▶ Address ─┐
                            │                                 └─ (Visit Salon)  ────────────┤
                            │                                                               ▼
                            │                                                       Slot Selection
                            │                                                               │
                            │                                                       Booking Summary
                            │                                                               │
                            │                                                      Booking Confirmed
                            │                                                               │
                            ├─ Bookings ─▶ Live Tracking ─▶ Arrival Verification (Start QR / OTP)
                            │                                       │
                            │                              Service In Progress
                            │                                       │
                            │                              Service Completion (End QR / OTP)
                            │                                       │
                            │                                    Payment
                            │                                       │
                            │                                    Review
                            ├─ Offers & Loyalty
                            └─ Profile ─▶ Favorites / Addresses / Language / Theme / Logout
```

---

## 5. Routing & Navigation

All 24 routes are declared in [`lib/app/app_routes.dart`](./lib/app/app_routes.dart) and registered in [`lib/app/app_pages.dart`](./lib/app/app_pages.dart).

| Route Constant | Path | View | Binding | Auth Guard |
| --- | --- | --- | --- | --- |
| `AppRoutes.splash` | `/splash` | `SplashView` | `SplashBinding` | No |
| `AppRoutes.login` | `/login` | `LoginView` | `AuthBinding` | No |
| `AppRoutes.otp` | `/otp` | `OtpView` | `AuthBinding` | No |
| `AppRoutes.main` | `/main` | `MainView` | `HomeBinding` | `AuthMiddleware` |
| `AppRoutes.salonList` | `/salon-list` | `SalonListView` | `SalonListBinding` | `AuthMiddleware` |
| `AppRoutes.salonDetail` | `/salon-detail` | `SalonDetailView` | `SalonDetailBinding` | `AuthMiddleware` |
| `AppRoutes.services` | `/services` | `ServicesView` | `ServicesBinding` | `AuthMiddleware` |
| `AppRoutes.serviceDetail` | `/service-detail` | `ServiceDetailView` | `ServiceDetailBinding` | `AuthMiddleware` |
| `AppRoutes.gallery` | `/gallery` | `HairstyleGalleryView` | `HairstyleGalleryBinding` | `AuthMiddleware` |
| `AppRoutes.cart` | `/cart` | `CartView` | `CartBinding` | `AuthMiddleware` |
| `AppRoutes.address` | `/address` | `AddressView` | `AddressBinding` | `AuthMiddleware` |
| `AppRoutes.slot` | `/slot` | `SlotSelectionView` | `SlotSelectionBinding` | `AuthMiddleware` |
| `AppRoutes.summary` | `/summary` | `BookingSummaryView` | `BookingSummaryBinding` | `AuthMiddleware` |
| `AppRoutes.confirmed` | `/confirmed` | `BookingConfirmedView` | `BookingConfirmedBinding` | `AuthMiddleware` |
| `AppRoutes.tracking` | `/tracking` | `LiveTrackingView` | `LiveTrackingBinding` | `AuthMiddleware` |
| `AppRoutes.arrivalVerify` | `/arrival-verify` | `ArrivalVerificationView` | `ArrivalVerificationBinding` | `AuthMiddleware` |
| `AppRoutes.inProgress` | `/in-progress` | `ServiceInProgressView` | `ServiceInProgressBinding` | `AuthMiddleware` |
| `AppRoutes.completionVerify` | `/completion-verify` | `ServiceCompletionView` | `ServiceCompletionBinding` | `AuthMiddleware` |
| `AppRoutes.payment` | `/payment` | `PaymentView` | `PaymentBinding` | `AuthMiddleware` |
| `AppRoutes.review` | `/review` | `ReviewView` | `ReviewBinding` | `AuthMiddleware` |
| `AppRoutes.bookings` | `/bookings` | `BookingsView` | `BookingsBinding` | `AuthMiddleware` |
| `AppRoutes.offers` | `/offers` | `OffersLoyaltyView` | `OffersLoyaltyBinding` | `AuthMiddleware` |
| `AppRoutes.favorites` | `/favorites` | `FavoritesView` | `FavoritesBinding` | `AuthMiddleware` |
| `AppRoutes.profile` | `/profile` | `ProfileView` | `ProfileBinding` | `AuthMiddleware` |

> **Current development note:**
> - In [`lib/app/app_middleware.dart`](./lib/app/app_middleware.dart), the redirect to `AppRoutes.login` is currently commented out so screens can be navigated freely during UI development. Uncomment it before production.
> - In [`lib/features/splash/controllers/splash_controller.dart`](./lib/features/splash/controllers/splash_controller.dart), the `AppUpdateService` and `SessionService` checks are currently commented out; Splash waits 2 seconds, reads the app version, and routes to `AppRoutes.login`.

### Bottom Navigation (`MainView`)

Hosted by a `PageView` in [`lib/features/home/views/main_view.dart`](./lib/features/home/views/main_view.dart):

1. **Home** (`HomeView`)
2. **Services** (`ServicesView`)
3. **Bookings** (`BookingsView`)
4. **Offers** (`OffersLoyaltyView`)
5. **Profile** (`ProfileView`)

---

## 6. Core Infrastructure

### Base Layer (`lib/base/`)
- **`BaseController`**: Provides reactive `isLoading` and `errorMessage` plus `safeCall()` to wrap any async/API operation with unified loader control and `ValidationErrorException` / `AppException` snackbar handling.
- **`BaseDataModel`**: Enforces `toJson()` on all domain models (paired with `factory Model.fromJson(...)`).
- **`BaseView<T>`**: Wraps screens in `AppScaffold` with shared access to `controller`, `theme`, `colorScheme`, `textTheme`, and optional `bottomNavigationBar`.

### Network Layer (`lib/core/network/`)
- **`ApiConstants`**: Reads `BASE_URL` via `--dart-define` (default: `https://api.example.com/v1`), sets 20s connect/receive timeouts, and defines all User App endpoint paths.
- **`ApiInterceptor`**:
  - Attaches `Accept: application/json`, `Accept-Language: <active locale>`, `X-App-Role: customer`, and `Authorization: Bearer <token>`.
  - Logs requests/responses/errors in debug mode only.
  - Automatically attempts a single token refresh on `401` responses via `POST /auth/refresh`; on failure, calls `SessionService.logout()`.
- **`ApiService`**: Dio wrapper (`get`, `post`, `put`, `delete`, `multipart`) mapping `DioException` into typed `AppException` instances.

Expected backend response envelope:

```json
{
  "success": true,
  "message": "OK",
  "data": {},
  "errors": null
}
```

### Services (`lib/services/`)

| Service | Responsibility |
| --- | --- |
| `StorageService` | Typed wrapper over `GetStorage` for non-sensitive preferences |
| `SessionService` | Stores access/refresh tokens in `flutter_secure_storage`, caches user profile, exposes `isLoggedIn` & `logout()` |
| `SalonContextService` | Tracks `activeSalonId` and `activeSalon` across single-salon and multi-salon modes |
| `LocationService` | Handles location permission checks, high-accuracy GPS position, distance calculation & geofence checks via `LocationUtils` |
| `ThemeService` | Persists and switches `ThemeMode` (`light`, `dark`, `system`) |
| `LocalizationService` | Persists and switches locale (`en_US`, `hi_IN`), defaults to device locale / English fallback |
| `FirebaseNotificationService` | Ready for FCM setup; handles notification taps and routes directly to target User App screens |
| `AppUpdateService` | Checks min/latest app versions from backend and shows soft or forced update dialogs |

### Push Notification Routing (User App)

Handled in [`lib/services/firebase_notification_services.dart`](./lib/services/firebase_notification_services.dart) using `data.type`:

| `data.type` | Action on Tap |
| --- | --- |
| `booking_accepted` | Navigate to `AppRoutes.tracking` with `bookingId` |
| `worker_on_the_way` | Navigate to `AppRoutes.tracking` with `bookingId` |
| `worker_arrived` | Navigate to `AppRoutes.arrivalVerify` with `bookingId` |
| `service_started` | Navigate to `AppRoutes.inProgress` with `bookingId` |
| `service_completed` | Navigate to `AppRoutes.review` with `bookingId` |
| `promo` | Navigate to `AppRoutes.offers` |

### Theme & Localization
- **Theme**: Material 3 light & dark themes built from `AppColor` tokens and `AppDimens` (`.dp` / `.sp`). Never hardcode colors or dimensions in views.
- **Localization**: English (`en_US`) and Hindi (`hi_IN`) via `AppTranslations`. Use `'key'.tr` (snake_case keys) across views; server-supplied content (service names, descriptions) is localized using the `Accept-Language` header.

---

## 7. Module-Wise Documentation

Below are all **23 feature modules** under `lib/features/`, grouped by user journey.

### A. Startup & Authentication

#### 1. `splash`
- **Route:** `/splash`
- **Files:** `SplashBinding`, `SplashController`, `SplashView`
- **How it works:**
  1. Displays app branding and reads the current version via `PackageInfo.fromPlatform()`.
  2. Target production flow: runs `AppUpdateService.checkForUpdate()`, checks `SessionService.isLoggedIn`, and routes to `AppRoutes.main` (authenticated) or `AppRoutes.login` (unauthenticated).
  3. Current dev state routes directly to `AppRoutes.login` after a 2-second delay.

#### 2. `auth`
- **Routes:** `/login`, `/otp`
- **Files:** `AuthBinding`, `AuthController`, `AuthRepository`, `UserModel`, `LoginView`, `OtpView`
- **How it works:**
  1. User enters phone number on `LoginView` → calls `POST /auth/send-otp`.
  2. User enters OTP on `OtpView` → calls `POST /auth/verify-otp`.
  3. First-time users can provide profile details (name, gender, photo) and grant location permission.
  4. Saves tokens securely via `SessionService`, registers FCM token via `POST /device/fcm-token`, and navigates to `AppRoutes.main`.

---

### B. Home & Salon Discovery

#### 3. `home`
- **Route:** `/main`
- **Files:** `HomeBinding`, `HomeController` (`SingleSalonHomeController` & `MultiSalonHomeController`), `HomeRepository`, `MainView`, `HomeView`
- **How it works:**
  - `MainView` hosts the 5-tab `PageView` and bottom navigation bar (`Home`, `Services`, `Bookings`, `Offers`, `Profile`).
  - `HomeBinding` binds `SingleSalonHomeController` or `MultiSalonHomeController` based on `AppConfig.mode` and also initializes the bindings for `Cart`, `Services`, `Bookings`, `OffersLoyalty`, and `Profile`.
  - **Single Salon Home:** Address header, notification bell, Men/Women toggle, Visit Salon / Home Service switch, search, banner slider, category icons, popular services, trending hairstyles, top-rated professionals, packages, and an active booking card with quick **Track** action.
  - **Multi-Salon Home:** Location header, search salons/services, nearby salons, top-rated salons, offers across salons, and categories.

#### 4. `salon_list` *(Multi-Salon Mode)*
- **Route:** `/salon-list`
- **Files:** `SalonListBinding`, `SalonListController`, `SalonListRepository`, `SalonListView`
- **How it works:** Fetches salons via `GET /salons` with filters (distance, rating, price, home service availability, gender-friendly), sorting options, and list/map toggle. Selecting a salon updates `SalonContextService` and opens `/salon-detail`.

#### 5. `salon_detail` *(Multi-Salon Mode)*
- **Route:** `/salon-detail`
- **Files:** `SalonDetailBinding`, `SalonDetailController`, `SalonDetailRepository`, `SalonModel`, `SalonDetailView`
- **How it works:** Fetches salon profile via `GET /salons/{id}` (cover images, rating, timings, address map, services, staff, gallery, reviews). Sets the active salon in `SalonContextService` and applies salon-specific branding within the detail screen. Tapping **Book** leads into the catalog/booking flow for that salon.

---

### C. Catalog & Inspiration

#### 6. `services`
- **Route:** `/services` (also tab 2 of `MainView`)
- **Files:** `ServicesBinding`, `ServicesController`, `ServicesRepository`, `CategoryModel`, `ServiceModel`, `ServicesView`
- **How it works:**
  - Loads categories (`GET /salons/{id}/categories?gender=`) and services (`GET /salons/{id}/services?gender=&availability=`) using `SalonContextService.activeSalonId`.
  - Supports category tabs, sub-category chips, gender filter (`men` / `women` / `unisex`), availability filter (`salon` / `home` / `both`), add-to-cart actions, and a sticky cart bar.
  - Dynamic filtering allows salon owners to update the catalog on the backend without requiring an app release.

#### 7. `service_detail`
- **Route:** `/service-detail`
- **Files:** `ServiceDetailBinding`, `ServiceDetailController`, `ServiceDetailView`
- **How it works:** Displays image/video carousel, description, inclusions, products used, duration, salon price, home service charge, before/after photos, and reviews. Users can **Add to Cart** or tap **Book Now**.

#### 8. `hairstyle_gallery`
- **Route:** `/gallery`
- **Files:** `HairstyleGalleryBinding`, `HairstyleGalleryController`, `HairstyleGalleryRepository`, `HairstyleModel`, `HairstyleGalleryView`
- **How it works:** Loads hairstyles via `GET /salons/{id}/hairstyles`. Shows a filterable grid (gender, hair length, hair type, occasion), style details, favorite toggle, and a **"Book this style"** shortcut linked to `linkedServiceId`.

#### 9. `favorites`
- **Route:** `/favorites`
- **Files:** `FavoritesBinding`, `FavoritesController`, `FavoritesRepository`, `FavoritesView`
- **How it works:** Manages saved services, hairstyles, and (in multi-salon mode) favorite salons via `/favorites`.

---

### D. Cart & Booking Checkout

#### 10. `cart`
- **Route:** `/cart`
- **Files:** `CartBinding`, `CartController`, `CartRepository`, `CartModel`, `CartView`
- **How it works:**
  - Holds `items`, `cartSalonId`, `orderType` (`salon` / `home`), and `couponCode`.
  - **Single-salon cart lock:** If the user tries to add a service from a different salon while the cart is non-empty, a confirmation dialog prompts to clear the existing cart first.
  - Computes a quick local fallback breakdown (subtotal, home travel fee, tax, discount, total) and syncs authoritative pricing from the backend via `POST /cart/price`.
  - Checkout routing (`proceedToCheckout()`): navigates to `/address` for **Home Service** or directly to `/slot` for **Visit Salon**.

#### 11. `address` *(Home Service)*
- **Route:** `/address`
- **Files:** `AddressBinding`, `AddressController`, `AddressRepository`, `AddressModel`, `AddressView`
- **How it works:** Lists saved addresses (`GET /addresses`), lets users add/delete addresses (`POST /addresses`, `DELETE /addresses/{id}`) using GPS via `LocationService` or map pin, and validates that the address lies within the salon's `serviceRadiusKm`.

#### 12. `slot_selection`
- **Route:** `/slot`
- **Files:** `SlotSelectionBinding`, `SlotSelectionController`, `SlotSelectionRepository`, `WorkerModel`, `SlotSelectionView`
- **How it works:** Fetches available time slots via `GET /slots?salonId=&date=&serviceIds=&workerId=` and professionals via `GET /salons/{id}/workers`. Supports choosing a date, slot, **Any available** or a specific professional, worker gender preference, and booking instructions.

#### 13. `booking_summary`
- **Route:** `/summary`
- **Files:** `BookingSummaryBinding`, `BookingSummaryController`, `BookingSummaryRepository`, `BookingSummaryView`
- **How it works:** Presents the complete order summary (services, date/slot, address or salon, chosen professional, itemized pricing, cancellation policy, and payment mode selection). On confirmation, calls `POST /bookings`, clears cart state, and routes to `/confirmed`.

#### 14. `booking_confirmed`
- **Route:** `/confirmed`
- **Files:** `BookingConfirmedBinding`, `BookingConfirmedController`, `BookingConfirmedView`
- **How it works:** Shows the generated booking ID, booking summary, **Track Order** button (navigates to `/tracking`), and **Add to Calendar** option.

---

### E. Bookings, Live Tracking & QR Verification

#### 15. `bookings`
- **Route:** `/bookings` (also tab 3 of `MainView`)
- **Files:** `BookingsBinding`, `BookingsController`, `BookingsRepository`, `BookingModel`, `BookingsView`
- **How it works:** Fetches bookings via `GET /bookings?status=` organized into tabs: **Upcoming**, **Ongoing**, **Completed**, and **Cancelled**. Supports viewing detail/timeline (`GET /bookings/{id}`), rescheduling (`POST /bookings/{id}/reschedule`), cancelling (`POST /bookings/{id}/cancel`), rebooking, and downloading/viewing invoices.

#### 16. `live_tracking`
- **Route:** `/tracking`
- **Files:** `LiveTrackingBinding`, `LiveTrackingController`, `LiveTrackingRepository`, `LiveTrackingView`
- **How it works:** Shows step-by-step booking status timeline, live map with worker's real-time location (subscribed to `booking:{id}` realtime channel), worker profile card (with verified badge), masked phone call (`url_launcher`), chat, trip sharing link, **SOS** button, and cancel/reschedule actions. When the worker arrives, transitions to `/arrival-verify`.

#### 17. `arrival_verification`
- **Route:** `/arrival-verify`
- **Files:** `ArrivalVerificationBinding`, `ArrivalVerificationController`, `ArrivalVerificationRepository`, `QrTokenModel`, `ArrivalVerificationView`
- **How it works:**
  1. Displays *"Your professional has arrived"* with the worker's photo.
  2. User scans the worker's short-lived **Start QR** using `AppQrScanner` (`mobile_scanner`) or enters the **4-digit fallback OTP**.
  3. Sends token/OTP + user's current GPS coordinates from `LocationService` to `POST /bookings/{id}/verify-start`.
  4. Once validated by the backend, the billable service timer starts and the app navigates to `/in-progress`.

#### 18. `service_in_progress`
- **Route:** `/in-progress`
- **Files:** `ServiceInProgressBinding`, `ServiceInProgressController`, `ServiceInProgressRepository`, `ServiceInProgressView`
- **How it works:** Displays the live elapsed service timer, list of active services, approval/rejection prompt if the worker requests an extra service (`POST /bookings/{id}/extra-service/respond`), masked call/chat, and **SOS** button. Transitions to `/completion-verify` once the worker completes the service.

#### 19. `service_completion`
- **Route:** `/completion-verify`
- **Files:** `ServiceCompletionBinding`, `ServiceCompletionController`, `ServiceCompletionRepository`, `ServiceCompletionView`
- **How it works:** User scans the worker's **End QR** (or enters the **4-digit fallback OTP**), calls `POST /bookings/{id}/verify-end`, stops the service timer, displays the final bill summary, offers a **Raise Issue** option, and proceeds to `/payment`.

---

### F. Payment, Reviews, Engagement & Profile

#### 20. `payment`
- **Route:** `/payment`
- **Files:** `PaymentBinding`, `PaymentController`, `PaymentRepository`, `PaymentView`
- **How it works:** Displays the invoice breakdown (services, approved add-ons, travel fee, tax, discount), lets the user pay online (`upi` / `card` / `wallet`) or confirm cash payment (`cash`), optionally add a tip, and submits via `POST /bookings/{id}/pay`. Navigates to `/review`.

#### 21. `review`
- **Route:** `/review`
- **Files:** `ReviewBinding`, `ReviewController`, `ReviewRepository`, `ReviewModel`, `ReviewView`
- **How it works:** Opens **only after End QR verification**. Lets the user rate the worker (1–5 stars), pick tags (*Punctual*, *Professional*, *Skilled*, *Hygienic*, *Polite*), write comments, upload photos, and rate the service and salon via `POST /bookings/{id}/review`. Users may submit or skip.

#### 22. `offers_loyalty`
- **Route:** `/offers` (also tab 4 of `MainView`)
- **Files:** `OffersLoyaltyBinding`, `OffersLoyaltyController`, `OffersLoyaltyRepository`, `PackageModel`, `OffersLoyaltyView`
- **How it works:** Fetches salon packages (`GET /salons/{id}/packages`), coupons (`GET /offers`), and loyalty points/referral details (`GET /loyalty`). Users can copy/apply coupon codes directly in the cart.

#### 23. `profile`
- **Route:** `/profile` (also tab 5 of `MainView`)
- **Files:** `ProfileBinding`, `ProfileController`, `ProfileView`
- **How it works:** Manages user profile details, saved addresses (`/address`), favorites (`/favorites`), payment history, notification preferences, **Language** switch (`en_US` / `hi_IN` via `LocalizationService`), **Theme** switch (`light` / `dark` / `system` via `ThemeService`), help/support, and logout (`SessionService.logout()`).

---

## 8. Core Flow: Booking, QR Verification & Review

### Booking Status State Machine

```text
requested ──▶ accepted ──▶ on_the_way ──▶ arrived ──▶ in_progress ──▶ completed
    │             │
    ├─ rejected / no_worker_found
    └─ cancelled (before arrival)
```

### End-to-End Sequence

```text
USER APP                          BACKEND                       (Worker / Salon)
   │  POST /bookings ───────────────▶│                                  │
   │                                 │── job_request (FCM) ────────────▶│
   │◄── booking_accepted ────────────│◄──────── accept ─────────────────│
   │                                 │◄──── on_the_way + live GPS ──────│
   │◄── live location (realtime) ────│                                  │
   │                                 │◄── "I've Arrived" (geofence) ────│
   │                                 │── generate START token ─────────▶│ displays Start QR + OTP
   │  scan START QR / enter OTP ────▶│  (POST /verify-start + GPS)      │
   │◄── verified, timer started ─────│── customer verified ────────────▶│
   │                  ··· service in progress ···                       │
   │                                 │◄── "Complete Service" ───────────│
   │                                 │── generate END token ───────────▶│ displays End QR + OTP
   │  scan END QR / enter OTP ──────▶│  (POST /verify-end + GPS)        │
   │◄── completed + payment ─────────│── completed ────────────────────▶│
   │  POST /bookings/{id}/pay ──────▶│                                  │
   │  POST /bookings/{id}/review ───▶│                                  │
```

### QR Token Design & Security Rules

The QR code never contains personal data; it carries only a short-lived signed token generated by the backend:

```json
{
  "t": "start",
  "b": "BKG_10293",
  "n": "a8f3c1",
  "e": 1767225600,
  "s": "<HMAC signature>"
}
```

- Generated **only by the backend** after worker arrival passes the geofence check (~100 m).
- One-time use (`n` nonce), expires in ~3 minutes (`e`).
- User app submits scanned token + its own GPS coordinates. Backend verifies signature, expiry, nonce, booking ownership, and proximity.
- **Fallback:** 4-digit OTP valid for the same window with limited attempts.
- **Start QR** starts the billable timer; **End QR** stops it.

### Safety Features
- Masked calling (real phone numbers are never exposed)
- **SOS button** on Live Tracking and Service In Progress screens
- Trip sharing link
- Verified professional badge and worker gender preference
- Only the assigned worker's signed QR can start/complete the job

---

## 9. Data Models & Enums

### Key Enums ([`lib/core/config/app_enums.dart`](./lib/core/config/app_enums.dart))

| Enum | Values |
| --- | --- |
| `UserRole` | `customer` (also defines `shop`, `worker` for shared backend compatibility) |
| `Gender` | `men`, `women`, `unisex` |
| `ServiceAvailability` | `salon`, `home`, `both` |
| `OrderType` | `salon`, `home` |
| `BookingStatus` | `requested`, `accepted`, `onTheWay` (`on_the_way`), `arrived`, `inProgress` (`in_progress`), `completed`, `cancelled`, `rejected` |
| `PaymentMode` | `upi`, `card`, `wallet`, `cash` |
| `PaymentStatus` | `pending`, `paid`, `refunded` |
| `QrType` | `start`, `end` |

### Main User App Models

| Model | Location | Key Fields |
| --- | --- | --- |
| `UserModel` | `features/auth/models/` | `id`, `name`, `phone`, `gender`, `photo`, `role`, `salonId` |
| `SalonModel` | `features/salon_detail/models/` | `id`, `name`, `logo`, `cover`, `theme`, `address`, `lat`, `lng`, `timings`, `serviceRadiusKm`, `rating` |
| `CategoryModel` | `features/services/models/` | `id`, `name`, `icon`, `gender`, `order` |
| `ServiceModel` | `features/services/models/` | `id`, `name`, `categoryId`, `gender`, `availability`, `price`, `homePrice`, `durationMin`, `images`, `description`, `isActive` |
| `HairstyleModel` | `features/hairstyle_gallery/models/` | `id`, `title`, `images`, `tags`, `gender`, `length`, `hairType`, `linkedServiceId`, `isFeatured` |
| `PackageModel` | `features/offers_loyalty/models/` | `id`, `name`, `serviceIds`, `price`, `validity` |
| `AddressModel` | `features/address/models/` | `id`, `label`, `line1`, `landmark`, `lat`, `lng` |
| `CartModel` | `features/cart/models/` | `salonId`, `items`, `couponCode`, `subtotal`, `travelFee`, `tax`, `discount`, `total` |
| `WorkerModel` | `features/slot_selection/models/` | `id`, `name`, `photo`, `skills`, `rating`, `isVerified`, `isOnline`, `lastLocation` |
| `BookingModel` | `features/bookings/models/` | `id`, `salonId`, `customer`, `worker`, `orderType`, `services`, `address`, `slotStart`, `status`, `timeline`, `payment`, `startedAt`, `endedAt` |
| `QrTokenModel` | `features/arrival_verification/models/` | `token`, `type`, `expiresAt`, `otp` |
| `ReviewModel` | `features/review/models/` | `id`, `bookingId`, `fromId`, `toId`, `direction`, `stars`, `tags`, `comment`, `photos` |

---

## 10. API Endpoints & Realtime Channels

All paths are relative to `ApiConstants.baseUrl` ([`lib/core/network/api_constants.dart`](./lib/core/network/api_constants.dart)). Authenticated endpoints require `Authorization: Bearer <token>`.

### Auth & Device

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/auth/send-otp` | Send OTP to user's phone |
| `POST` | `/auth/verify-otp` | Verify OTP; returns tokens and user profile |
| `POST` | `/auth/refresh` | Refresh access token |
| `POST` | `/auth/logout` | Logout and clear FCM token |
| `GET/PUT` | `/auth/profile` | Read / update user profile |
| `POST` | `/device/fcm-token` | Register FCM device token |
| `GET` | `/app/version` | Min/latest app version for update check |

### Catalog

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/salons` | List salons (multi-salon mode) with filters |
| `GET` | `/salons/{id}` | Salon profile, branding & timings |
| `GET` | `/salons/{id}/categories?gender=` | Service categories |
| `GET` | `/salons/{id}/services?gender=&availability=` | Services filtered by gender & mode |
| `GET` | `/salons/{id}/hairstyles` | Hairstyle gallery |
| `GET` | `/salons/{id}/packages` | Packages and combos |
| `GET` | `/salons/{id}/workers` | Professionals list |

### Booking, Verification, Payment & Review

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/slots?salonId=&date=&serviceIds=&workerId=` | Available time slots |
| `POST` | `/cart/price` | Price calculation (travel fee, tax, coupon) |
| `POST` | `/bookings` | Create booking |
| `GET` | `/bookings?status=` | List user's bookings |
| `GET` | `/bookings/{id}` | Booking detail & timeline |
| `POST` | `/bookings/{id}/cancel` | Cancel booking |
| `POST` | `/bookings/{id}/reschedule` | Reschedule booking |
| `POST` | `/bookings/{id}/verify-start` | Verify Start QR / OTP |
| `POST` | `/bookings/{id}/verify-end` | Verify End QR / OTP |
| `POST` | `/bookings/{id}/extra-service/respond` | Approve/reject extra service request |
| `POST` | `/bookings/{id}/pay` | Online payment / confirm cash |
| `POST` | `/bookings/{id}/review` | Submit worker, service & salon review |

### Addresses, Offers, Loyalty & Favorites

| Method | Path | Purpose |
| --- | --- | --- |
| `GET/POST` | `/addresses` | List / add saved addresses |
| `DELETE` | `/addresses/{id}` | Remove saved address |
| `GET` | `/offers` | Available coupons and offers |
| `GET` | `/loyalty` | Loyalty points and referral info |
| `GET/POST/DELETE` | `/favorites` | Saved services, styles & salons |

### Realtime Channel
- `booking:{id}` — Receives status changes, worker live GPS location, and QR verification events.

---

## 11. Permissions & Platform Setup

| Permission | Used For |
| --- | --- |
| Location (while in use) | Home service addresses, service-area check, QR verification proximity check |
| Camera | Scanning worker Start QR & End QR codes, optional review photos |
| Notifications | Booking updates, worker arrival, promo alerts |
| Phone call | Masked calling via `url_launcher` |

- **Android:** Add Google Maps API key (when maps are enabled) and `google-services.json` (when Firebase is enabled).
- **iOS:** Add usage descriptions in `Info.plist` for camera, location (when in use), and photo library; enable Remote Notifications background mode when Firebase is added.
- **Flavors:** Configure `dev`, `staging`, and `prod` with separate `BASE_URL`, Firebase projects, and app IDs alongside `APP_MODE=single|multi`.

---

## 12. Coding Conventions & Testing

| Item | Rule | Example |
| --- | --- | --- |
| Files | `snake_case.dart` | `cart_controller.dart` |
| Classes | `PascalCase` | `CartController` |
| Routes | `kebab-case` paths in `AppRoutes` | `'/arrival-verify'` |
| Rx variables | Plain nouns with `.obs` | `final bookings = <BookingModel>[].obs;` |
| Translation keys | `snake_case` with `.tr` | `'book_now'.tr` |
| Assets & icons | Defined in `AppAssets` | `AppAssets.homeIcon` |
| Spacing & sizes | `AppDimens` only | `AppDimens.padding16`, `16.dp` |

### Key Rules
1. No API calls in views and no `BuildContext` logic in controllers.
2. Every data screen handles four states: **loading**, **error (with retry)**, **empty**, and **success**.
3. Every controller extends `BaseController` and executes async work via `safeCall()`.
4. Dispose `TextEditingController`s, timers, and stream subscriptions inside `onClose()`.
5. Never store auth tokens in plain `GetStorage` — use `flutter_secure_storage` via `SessionService`.
6. Use `Get.lazyPut(..., fenix: true)` for feature bindings; reserve `Get.put(permanent: true)` for core services in `init_app.dart`.

### Running Tests

```bash
flutter pub get
flutter analyze
flutter test
```

Existing tests cover:
- [`test/cart_controller_test.dart`](./test/cart_controller_test.dart) — adding, incrementing, removing services, home-service pricing & travel fee
- [`test/location_utils_test.dart`](./test/location_utils_test.dart) — distance & geofence math
- [`test/widget_test.dart`](./test/widget_test.dart) — `AppTheme` and `AppTranslations` smoke test

### Screen Definition of Done
- Works in both light and dark themes.
- Uses `.tr` strings for English and Hindi.
- Handles loading, empty, and error states.
- Disposes resources properly in `onClose()`.
- Verified on small (360 dp wide) and large phone screens.

---

## 13. Development Roadmap (User App)

| Phase | Scope |
| --- | --- |
| **0. Foundation** | Project structure, `init_app`, light/dark theme, localization (`en`/`hi`), routing + middleware, base classes, Dio + interceptor, core services |
| **1. Auth** | Splash, login/OTP, session persistence, profile setup |
| **2. Catalog (Single Salon)** | Home, services, service detail, hairstyle gallery |
| **3. Booking** | Cart (with price quote & salon lock), address, slot selection, booking summary, confirmation |
| **4. Live Service** | Bookings list, live tracking, Start QR verification, service in progress, End QR verification, payment |
| **5. Reviews & Engagement** | Post-service reviews, offers, loyalty, referral, favorites, push campaigns |
| **6. Multi-Salon Mode** | Discovery Home, salon list & filters, salon detail, favorite salons |
| **7. Hardening** | SOS, analytics, crash reporting, live maps/realtime/payment SDK wiring, QA & store release |
