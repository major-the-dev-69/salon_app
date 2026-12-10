# Salon Platform: Flutter Apps Documentation

Flutter + GetX architecture for two apps:

1. **Salon Manager App** (roles: Shop/Owner and Worker)
2. **User App** (modes: Single Salon View and Multiple Salon View)

---

## Table of Contents

1. [Overview](#1-overview)
2. [Tech Stack and Packages](#2-tech-stack-and-packages)
3. [Project Structure (Updated)](#3-project-structure-updated)
4. [Architecture Rules](#4-architecture-rules)
5. [App Bootstrap and Dependency Injection](#5-app-bootstrap-and-dependency-injection)
6. [Routing](#6-routing)
7. [Theme](#7-theme)
8. [Localization](#8-localization)
9. [Base Layer](#9-base-layer)
10. [Network Layer](#10-network-layer)
11. [Services](#11-services)
12. [App 1: Salon Manager App](#12-app-1-salon-manager-app)
13. [App 2: User App](#13-app-2-user-app)
14. [Core Flow: Booking, QR Verification, Review](#14-core-flow-booking-qr-verification-review)
15. [Attendance Flow (QR + GPS)](#15-attendance-flow-qr--gps)
16. [Data Models and Enums](#16-data-models-and-enums)
17. [API Endpoint List](#17-api-endpoint-list)
18. [Permissions and Platform Setup](#18-permissions-and-platform-setup)
19. [Naming and Coding Conventions](#19-naming-and-coding-conventions)
20. [Development Roadmap](#20-development-roadmap)

---

## 1. Overview

| Item | Salon Manager App | User App |
|---|---|---|
| Audience | Salon owner/manager and workers | Customers |
| Roles/Modes | `shop` (owner), `worker` | `singleSalon`, `multiSalon` |
| Purpose | Manage services, staff, attendance, orders, payments. Workers check in, accept jobs, and perform home visits | Browse services, book salon or home service, track the worker, verify by QR, pay, review |
| Login | Phone/Employee ID + OTP/PIN | Phone + OTP |

### Why two apps share one structure
Both apps use the same folder layout (`app`, `base`, `components`, `core`, `features`, `services`), so developers can move between them easily. Common code (base classes, components, network, theme) can later be moved into a shared Dart package (`salon_core`) if duplication becomes a problem.

---

## 2. Tech Stack and Packages

| Purpose | Package |
|---|---|
| State, DI, routing | `get` |
| HTTP | `dio` |
| Local storage | `get_storage` (or `shared_preferences`), `flutter_secure_storage` for tokens |
| Push notifications | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| Maps and location | `google_maps_flutter`, `geolocator`, `geocoding`, `flutter_polyline_points` |
| QR generate / scan | `qr_flutter`, `mobile_scanner` |
| Mock location check | `safe_device` (or `trust_location`) |
| Images | `cached_network_image`, `image_picker` |
| Realtime (tracking) | `web_socket_channel` or Firebase Realtime DB / Firestore |
| Payments | `razorpay_flutter` (or your gateway) |
| Misc | `intl`, `permission_handler`, `url_launcher`, `connectivity_plus`, `package_info_plus`, `shimmer`, `lottie` |

---

## 3. Project Structure (Updated)

Your existing structure is kept. Additions are marked `NEW`.

```
lib/
├── main.dart
│
├── app/
│   ├── app_routes.dart               # route names + GetPage list
│   ├── app_pages.dart                # NEW (optional): GetPage list separated from names
│   ├── app_middleware.dart           # NEW: auth / role guard
│   └── init_app.dart                 # Firebase, storage, Get.put of core services
│
├── base/
│   ├── base_controller.dart          # loading, error, safe api call
│   ├── base_data_model.dart          # fromJson/toJson contract
│   └── base_widget.dart              # GetView wrapper with common behaviour
│
├── components/
│   ├── app_buttons.dart
│   ├── app_image_view.dart
│   ├── app_*.dart                    # (file hidden in your screenshot, e.g. app_dialogs / app_list_tile)
│   ├── app_scaffold.dart
│   ├── app_snack_bar.dart
│   ├── app_state_widgets.dart        # loading / error / success states
│   ├── app_text_fields.dart
│   ├── empty_state_widget.dart
│   ├── app_rating_bar.dart           # NEW
│   ├── app_qr_view.dart              # NEW: QR display with countdown
│   ├── app_qr_scanner.dart           # NEW: camera scanner widget
│   └── app_map_view.dart             # NEW
│
├── core/
│   ├── error/
│   │   ├── validation_error_exception.dart
│   │   └── app_exception.dart        # NEW: network / auth / server exceptions
│   ├── network/
│   │   ├── api_constants.dart
│   │   ├── api_interceptor.dart
│   │   └── api_services.dart
│   ├── style/
│   │   ├── color/app_color.dart
│   │   └── theme/app_theme.dart
│   ├── localization/                 # NEW
│   │   ├── app_translations.dart     # extends Translations
│   │   ├── localization_service.dart # locale switch + persistence
│   │   ├── en_us.dart
│   │   └── hi_in.dart
│   ├── config/                       # NEW
│   │   ├── app_config.dart           # flavor, salonId, AppMode (user app)
│   │   └── app_enums.dart            # roles, booking status, etc.
│   └── utils/
│       ├── app_assets.dart
│       ├── app_dimens.dart
│       ├── app_validators.dart       # NEW
│       ├── date_time_utils.dart      # NEW
│       └── location_utils.dart       # NEW: distance, geofence math
│
├── features/                         # one folder per feature (see sections 12 and 13)
│   └── <feature_name>/
│       ├── bindings/<feature>_binding.dart
│       ├── controllers/<feature>_controller.dart
│       ├── models/<feature>_model.dart
│       ├── repository/<feature>_repository.dart
│       ├── views/<feature>_view.dart
│       └── widgets/                  # widgets used only by this feature
│
└── services/
    ├── app_update_service.dart
    ├── firebase_notification_services.dart
    ├── session_service.dart          # token, user, role, logout
    ├── location_service.dart         # NEW: GPS stream, permission, mock check
    ├── theme_service.dart            # NEW: light/dark persistence
    └── storage_service.dart          # NEW: wrapper over get_storage
```

### Feature folder layout in the Salon Manager App

```
features/
├── splash/
├── auth/                  # login, otp, role detection
├── shop/                  # OWNER ROLE
│   ├── dashboard/
│   ├── orders/
│   ├── assign_worker/
│   ├── live_map/
│   ├── services_management/
│   ├── packages_offers/
│   ├── gallery_management/
│   ├── staff_management/
│   ├── attendance_qr/
│   ├── attendance_dashboard/
│   ├── payroll/
│   ├── reviews/
│   ├── customers/
│   ├── billing/
│   ├── reports/
│   └── settings/
├── worker/                # WORKER ROLE
│   ├── home/
│   ├── attendance_scan/
│   ├── attendance_history/
│   ├── leave/
│   ├── job_request/
│   ├── jobs/
│   ├── job_detail/
│   ├── navigation/
│   ├── arrival_qr/
│   ├── service_progress/
│   ├── complete_qr/
│   ├── collect_payment/
│   ├── review_customer/
│   ├── earnings/
│   └── profile/
└── common/                # shared by both roles
    ├── notifications/
    └── language_settings/
```

### Feature folder layout in the User App

```
features/
├── splash/
├── auth/
├── home/                  # switches layout by AppMode
├── salon_list/            # MULTI SALON only
├── salon_detail/          # MULTI SALON only (single mode uses home directly)
├── services/
├── service_detail/
├── hairstyle_gallery/
├── cart/
├── address/
├── slot_selection/
├── booking_summary/
├── booking_confirmed/
├── bookings/
├── live_tracking/
├── arrival_verification/  # scan worker's Start QR
├── service_in_progress/
├── service_completion/    # scan worker's End QR
├── payment/
├── review/
├── offers_loyalty/
├── favorites/
└── profile/
```

---

## 4. Architecture Rules

**Pattern:** Feature-first, MVC-style with GetX.

```
View (UI only)  →  Controller (state + logic)  →  Repository (API calls)  →  ApiService (Dio)
```

| Layer | Responsibility | Must NOT |
|---|---|---|
| View | Render UI, read `Obx` state, call controller methods | Call APIs, hold business logic |
| Controller | Hold `Rx` state, validate, call repository, navigate | Build widgets, use `BuildContext` for logic |
| Repository | Map API responses to models | Know about UI |
| Model | Parse JSON (extends `BaseDataModel`) | Contain UI logic |
| Service | App-wide singletons (session, location, notification) | Depend on a specific screen |

### Dependency injection policy

| Type | Method | Where | Lifetime |
|---|---|---|---|
| Core singletons (`StorageService`, `SessionService`, `ApiService`, `LocalizationService`, `ThemeService`, `LocationService`) | `Get.put(..., permanent: true)` | `init_app.dart` | Whole app life |
| Feature controllers | `Get.lazyPut(() => X(), fenix: true)` | Feature `Binding` class | Created on first use, auto-disposed when route is removed, recreated if needed (`fenix`) |
| Repositories | `Get.lazyPut(() => XRepository())` | Feature `Binding` class | Created on first use |
| Shared controllers needed across screens (e.g. `CartController`) | `Get.put(..., permanent: true)` in a parent binding, or `Get.lazyPut(fenix: true)` | Binding of the first screen using it | As needed |

---

## 5. App Bootstrap and Dependency Injection

### `main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/app_routes.dart';
import 'app/init_app.dart';
import 'core/localization/app_translations.dart';
import 'core/localization/localization_service.dart';
import 'core/style/theme/app_theme.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initApp(); // storage, firebase, permanent services
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Salon',
      // Theme
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: Get.find<ThemeService>().themeMode,
      // Localization
      translations: AppTranslations(),
      locale: LocalizationService.initialLocale,
      fallbackLocale: LocalizationService.fallbackLocale,
      supportedLocales: LocalizationService.supportedLocales,
      // Routing
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
```

### `app/init_app.dart`

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

Future<void> initApp() async {
  await GetStorage.init();
  await Firebase.initializeApp();

  // ---- Permanent core services (Get.put) ----
  Get.put<StorageService>(StorageService(), permanent: true);
  Get.put<SessionService>(SessionService(), permanent: true);
  Get.put<ThemeService>(ThemeService(), permanent: true);
  Get.put<LocalizationService>(LocalizationService(), permanent: true);
  Get.put<ApiService>(ApiService(), permanent: true);          // Dio + interceptor
  Get.put<LocationService>(LocationService(), permanent: true);

  // Services with async init
  await Get.putAsync<FirebaseNotificationService>(
    () async => FirebaseNotificationService().init(),
    permanent: true,
  );
  Get.put<AppUpdateService>(AppUpdateService(), permanent: true);
}
```

> Rule: only things that must live for the whole app go in `init_app.dart`. Everything feature-specific goes into a `Binding`.

### Feature binding example (`Get.lazyPut`)

```dart
class BookingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingsRepository>(() => BookingsRepository());
    Get.lazyPut<BookingsController>(
      () => BookingsController(Get.find<BookingsRepository>()),
      fenix: true,
    );
  }
}
```

### Controller and View example

```dart
class BookingsController extends BaseController {
  BookingsController(this._repo);
  final BookingsRepository _repo;

  final bookings = <BookingModel>[].obs;
  final selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    await safeCall(() async {
      bookings.assignAll(await _repo.getBookings(status: selectedTab.value));
    });
  }
}

class BookingsView extends BaseView<BookingsController> {
  const BookingsView({super.key});

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) return const AppLoadingState();
      if (controller.bookings.isEmpty) {
        return EmptyStateWidget(title: 'no_bookings'.tr);
      }
      return ListView.builder(
        itemCount: controller.bookings.length,
        itemBuilder: (_, i) => BookingCard(booking: controller.bookings[i]),
      );
    });
  }
}
```

---

## 6. Routing

### `app/app_routes.dart` (Salon Manager App)

```dart
abstract class AppRoutes {
  // Common
  static const splash = '/splash';
  static const login = '/login';
  static const otp = '/otp';

  // Shop (owner)
  static const shopHome = '/shop/home';
  static const shopOrders = '/shop/orders';
  static const shopAssignWorker = '/shop/assign-worker';
  static const shopLiveMap = '/shop/live-map';
  static const shopServices = '/shop/services';
  static const shopServiceForm = '/shop/service-form';
  static const shopPackages = '/shop/packages';
  static const shopGallery = '/shop/gallery';
  static const shopStaff = '/shop/staff';
  static const shopAttendanceQr = '/shop/attendance-qr';
  static const shopAttendance = '/shop/attendance';
  static const shopPayroll = '/shop/payroll';
  static const shopReviews = '/shop/reviews';
  static const shopCustomers = '/shop/customers';
  static const shopBilling = '/shop/billing';
  static const shopReports = '/shop/reports';
  static const shopSettings = '/shop/settings';

  // Worker
  static const workerHome = '/worker/home';
  static const workerAttendanceScan = '/worker/attendance-scan';
  static const workerAttendanceHistory = '/worker/attendance-history';
  static const workerLeave = '/worker/leave';
  static const workerJobs = '/worker/jobs';
  static const workerJobDetail = '/worker/job-detail';
  static const workerNavigation = '/worker/navigation';
  static const workerArrivalQr = '/worker/arrival-qr';
  static const workerInProgress = '/worker/in-progress';
  static const workerCompleteQr = '/worker/complete-qr';
  static const workerCollectPayment = '/worker/collect-payment';
  static const workerReview = '/worker/review';
  static const workerEarnings = '/worker/earnings';
  static const workerProfile = '/worker/profile';
}
```

### `app/app_pages.dart`

```dart
abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView(), binding: SplashBinding()),
    GetPage(name: AppRoutes.login,  page: () => const LoginView(),  binding: AuthBinding()),

    // ---------- SHOP ----------
    GetPage(
      name: AppRoutes.shopHome,
      page: () => const ShopDashboardView(),
      binding: ShopDashboardBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.shop)],
    ),
    GetPage(
      name: AppRoutes.shopServices,
      page: () => const ServicesManagementView(),
      binding: ServicesManagementBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.shop)],
    ),

    // ---------- WORKER ----------
    GetPage(
      name: AppRoutes.workerHome,
      page: () => const WorkerHomeView(),
      binding: WorkerHomeBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware(UserRole.worker)],
    ),
    // ...remaining pages follow the same pattern
  ];
}
```

### `app/app_middleware.dart`

```dart
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final session = Get.find<SessionService>();
    return session.isLoggedIn ? null : const RouteSettings(name: AppRoutes.login);
  }
}

class RoleMiddleware extends GetMiddleware {
  RoleMiddleware(this.required);
  final UserRole required;

  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final role = Get.find<SessionService>().role;
    if (role == required) return null;
    return RouteSettings(
      name: role == UserRole.shop ? AppRoutes.shopHome : AppRoutes.workerHome,
    );
  }
}
```

### Role-based landing after login

```
Splash
  ├─ no token                 → Login
  ├─ token + role = shop      → /shop/home
  └─ token + role = worker    → /worker/home
```

### User App routes (summary)

```dart
abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const otp = '/otp';
  static const main = '/main';                 // bottom nav host
  static const salonList = '/salon-list';      // multi mode only
  static const salonDetail = '/salon-detail';  // multi mode only
  static const services = '/services';
  static const serviceDetail = '/service-detail';
  static const gallery = '/gallery';
  static const cart = '/cart';
  static const address = '/address';
  static const slot = '/slot';
  static const summary = '/summary';
  static const confirmed = '/confirmed';
  static const tracking = '/tracking';
  static const arrivalVerify = '/arrival-verify';
  static const inProgress = '/in-progress';
  static const completionVerify = '/completion-verify';
  static const payment = '/payment';
  static const review = '/review';
  static const bookings = '/bookings';
  static const offers = '/offers';
  static const profile = '/profile';
}
```

---

## 7. Theme

### Color tokens (`core/style/color/app_color.dart`)

```dart
abstract class AppColor {
  static const primary = Color(0xFF6C3BAA);
  static const primaryDark = Color(0xFF4B2680);
  static const secondary = Color(0xFFE8A33D);
  static const success = Color(0xFF2E9E5B);
  static const warning = Color(0xFFF2A100);
  static const error = Color(0xFFD64545);

  // Light
  static const lightBg = Color(0xFFF7F5FA);
  static const lightSurface = Colors.white;
  static const lightText = Color(0xFF1C1B1F);
  static const lightSubText = Color(0xFF6B6872);

  // Dark
  static const darkBg = Color(0xFF121014);
  static const darkSurface = Color(0xFF1E1B22);
  static const darkText = Color(0xFFF1EFF4);
  static const darkSubText = Color(0xFFA9A5B1);
}
```

### `core/style/theme/app_theme.dart`

```dart
abstract class AppTheme {
  static ThemeData get light => _base(Brightness.light);
  static ThemeData get dark => _base(Brightness.dark);

  static ThemeData _base(Brightness b) {
    final isLight = b == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColor.primary,
      brightness: b,
      secondary: AppColor.secondary,
      error: AppColor.error,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: isLight ? AppColor.lightBg : AppColor.darkBg,
      cardColor: isLight ? AppColor.lightSurface : AppColor.darkSurface,
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: isLight ? AppColor.lightSurface : AppColor.darkSurface,
        foregroundColor: isLight ? AppColor.lightText : AppColor.darkText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppDimens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radius12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide.none,
        ),
      ),
      textTheme: _textTheme(isLight),
    );
  }
}
```

### `services/theme_service.dart`

```dart
class ThemeService extends GetxService {
  static const _key = 'theme_mode';
  final _box = Get.find<StorageService>();

  ThemeMode get themeMode {
    switch (_box.read<String>(_key)) {
      case 'light': return ThemeMode.light;
      case 'dark':  return ThemeMode.dark;
      default:      return ThemeMode.system;
    }
  }

  void setTheme(ThemeMode mode) {
    _box.write(_key, mode.name);
    Get.changeThemeMode(mode);
  }
}
```

Rules: never hardcode colors or sizes in views. Use `Theme.of(context)`, `AppColor`, and `AppDimens`.

---

## 8. Localization

Supported at launch: **English (`en_US`)** and **Hindi (`hi_IN`)**. Adding a language only needs one new file plus one entry in the translations map.

### `core/localization/en_us.dart`

```dart
const Map<String, String> enUS = {
  'app_name': 'Salon',
  'login': 'Login',
  'enter_phone': 'Enter phone number',
  'verify_otp': 'Verify OTP',
  'men': 'Men',
  'women': 'Women',
  'visit_salon': 'Visit Salon',
  'home_service': 'Home Service',
  'book_now': 'Book Now',
  'check_in': 'Scan QR to Check In',
  'accept': 'Accept',
  'reject': 'Reject',
  'on_the_way': "I'm on the way",
  'arrived': "I've Arrived",
  'start_service': 'Start Service',
  'complete_service': 'Complete Service',
  'rate_worker': 'Rate your professional',
  'rate_customer': 'Rate your customer',
  'no_bookings': 'No bookings yet',
  'something_wrong': 'Something went wrong',
  // add all UI strings here, grouped by feature
};
```

### `core/localization/hi_in.dart`

```dart
const Map<String, String> hiIN = {
  'app_name': 'सैलून',
  'login': 'लॉगिन',
  'enter_phone': 'फ़ोन नंबर दर्ज करें',
  'verify_otp': 'OTP सत्यापित करें',
  'men': 'पुरुष',
  'women': 'महिला',
  'visit_salon': 'सैलून जाएं',
  'home_service': 'होम सर्विस',
  'book_now': 'अभी बुक करें',
  'check_in': 'चेक-इन के लिए QR स्कैन करें',
  'accept': 'स्वीकार करें',
  'reject': 'अस्वीकार करें',
  'on_the_way': 'मैं रास्ते में हूँ',
  'arrived': 'मैं पहुँच गया हूँ',
  'start_service': 'सर्विस शुरू करें',
  'complete_service': 'सर्विस पूरी करें',
  'rate_worker': 'अपने प्रोफेशनल को रेट करें',
  'rate_customer': 'ग्राहक को रेट करें',
  'no_bookings': 'अभी कोई बुकिंग नहीं',
  'something_wrong': 'कुछ गलत हो गया',
};
```

### `core/localization/app_translations.dart`

```dart
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': enUS,
        'hi_IN': hiIN,
      };
}
```

### `core/localization/localization_service.dart`

```dart
class LocalizationService extends GetxService {
  static const _key = 'locale';

  static const fallbackLocale = Locale('en', 'US');
  static const supportedLocales = [Locale('en', 'US'), Locale('hi', 'IN')];

  static Locale get initialLocale {
    final code = GetStorage().read<String>(_key);
    if (code == null) return Get.deviceLocale ?? fallbackLocale;
    final p = code.split('_');
    return Locale(p[0], p[1]);
  }

  void changeLocale(Locale locale) {
    GetStorage().write(_key, '${locale.languageCode}_${locale.countryCode}');
    Get.updateLocale(locale);
  }
}
```

Usage: `Text('book_now'.tr)`, with parameters `'welcome_user'.trParams({'name': name})`.

Rules: no hardcoded strings in views, and use `.tr` everywhere. Keep keys in `snake_case`, and format dates, currency, and numbers with `intl` using the active locale. Server-supplied content (service names, descriptions) is returned by the API in the requested language via the `Accept-Language` header, which the interceptor adds automatically.

---

## 9. Base Layer

### `base/base_controller.dart`

```dart
abstract class BaseController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = RxnString();

  /// Wraps any API/async call with loading + error handling.
  Future<T?> safeCall<T>(
    Future<T> Function() action, {
    bool showLoader = true,
    bool showErrorSnack = true,
  }) async {
    try {
      if (showLoader) isLoading.value = true;
      errorMessage.value = null;
      return await action();
    } on ValidationErrorException catch (e) {
      errorMessage.value = e.message;
      if (showErrorSnack) AppSnackBar.error(e.message);
    } on AppException catch (e) {
      errorMessage.value = e.message;
      if (showErrorSnack) AppSnackBar.error(e.message);
    } catch (_) {
      errorMessage.value = 'something_wrong'.tr;
      if (showErrorSnack) AppSnackBar.error('something_wrong'.tr);
    } finally {
      if (showLoader) isLoading.value = false;
    }
    return null;
  }
}
```

### `base/base_data_model.dart`

```dart
abstract class BaseDataModel {
  const BaseDataModel();
  Map<String, dynamic> toJson();
}
```

Every model has a `factory X.fromJson(Map<String, dynamic>)` and implements `toJson()`.

### `base/base_widget.dart`

```dart
abstract class BaseView<T extends BaseController> extends GetView<T> {
  const BaseView({super.key});

  String? get title => null;
  bool get showAppBar => true;
  Widget buildBody(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      showAppBar: showAppBar,
      body: buildBody(context),
    );
  }
}
```

---

## 10. Network Layer

| File | Responsibility |
|---|---|
| `api_constants.dart` | Base URLs per flavor, endpoint paths, timeouts |
| `api_interceptor.dart` | Adds `Authorization`, `Accept-Language`, `X-App-Role` headers. On `401` refreshes the token once, otherwise logs out. Logs in debug mode only |
| `api_services.dart` | Dio wrapper: `get`, `post`, `put`, `delete`, `multipart`. Converts `DioException` to `AppException` |

```dart
abstract class ApiConstants {
  static const baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'https://api.example.com/v1');
  static const connectTimeout = Duration(seconds: 20);

  // Auth
  static const sendOtp = '/auth/send-otp';
  static const verifyOtp = '/auth/verify-otp';
  static const refreshToken = '/auth/refresh';
  // ...see section 17
}
```

Standard response envelope expected from the backend:

```json
{ "success": true, "message": "OK", "data": { }, "errors": null }
```

---

## 11. Services

| Service | Responsibility |
|---|---|
| `SessionService` | Stores access/refresh token (secure storage), user profile, role. Exposes `isLoggedIn`, `role`, `logout()` |
| `StorageService` | Typed wrapper over `GetStorage` |
| `FirebaseNotificationService` | FCM permission, token upload to backend, foreground local notification, tap-to-route handling (e.g. job request opens the Job Request screen) |
| `AppUpdateService` | Checks min/latest version from the backend. Shows soft or forced update dialog |
| `LocationService` | Permission flow, current position, live stream (worker app), distance/geofence helpers, mock-location detection |
| `ThemeService`, `LocalizationService` | See sections 7 and 8 |

### Notification types (FCM `data.type`)

| Type | Receiver | Action on tap |
|---|---|---|
| `job_request` | Worker | Open Job Request screen with countdown |
| `booking_accepted` | User | Open Live Tracking |
| `worker_on_the_way` / `worker_arrived` | User | Open Live Tracking / Arrival Verification |
| `service_started` / `service_completed` | Both | Open In Progress / Review |
| `leave_request` | Shop | Attendance Dashboard |
| `leave_status` | Worker | Leave screen |
| `promo` | User | Offers screen |

---

## 12. App 1: Salon Manager App

One app, one login. After login the backend returns `role`, and the app routes to the correct home. The bottom navigation and drawer differ by role.

### 12.1 Authentication (common)

**Screens:** Splash, Login, OTP.

**Flow**
1. Splash checks `SessionService.isLoggedIn`, then runs `AppUpdateService` check.
2. Login: phone or employee ID, then OTP or PIN.
3. Response includes `role: shop | worker`, `salonId`, tokens.
4. Save session, register FCM token, route to the role's home.

---

### 12.2 Shop Role (Owner / Manager)

**Bottom navigation:** Dashboard, Orders, Staff, Attendance, More.

| # | Screen | Controller | Key content and behaviour |
|---|---|---|---|
| 1 | Dashboard | `ShopDashboardController` | Today's revenue, bookings, active home jobs, staff present. Live alerts (late worker, job rejected, complaint). Quick actions: Add service, Add staff, Show attendance QR |
| 2 | Orders | `OrdersController` | Tabs: New, Assigned, Ongoing, Completed, Cancelled. Filter by salon/home, date, worker. Order detail shows timeline, QR verification status, payment |
| 3 | Assign Worker | `AssignWorkerController` | Auto-assign or manual. Worker list with distance, availability, skills, rating. Reassign |
| 4 | Live Map | `LiveMapController` | All workers on map, colored by status (available, on the way, in service, offline). Tap to see current job and trail. Realtime via socket |
| 5 | Services Management | `ServicesManagementController` | Tabs: Men, Women, Unisex. Add, edit, delete, reorder, on/off |
| 6 | Add / Edit Service | `ServiceFormController` | Name, category, gender, price, duration, images/video, availability (Salon, Home, Both), home price, eligible workers |
| 7 | Packages and Offers | `PackagesOffersController` | Combos, coupons, seasonal offers, banners |
| 8 | Gallery Management | `GalleryManagementController` | Upload hairstyles with tags, featured flag, before/after sets |
| 9 | Staff Management | `StaffManagementController` | Staff list, add/edit worker, skills, shifts, permissions, verification documents |
| 10 | Attendance QR | `AttendanceQrController` | Display or print salon QR (static or rotating every N seconds). Geofence radius on map |
| 11 | Attendance Dashboard | `AttendanceDashboardController` | Present, absent, late, on-leave counts. Per-worker timeline. Approve/reject leave. Monthly export |
| 12 | Payroll and Commission | `PayrollController` | Salary from attendance, commission rules (salon vs home), payout status |
| 13 | Reviews | `ShopReviewsController` | Customer→worker and worker→customer reviews. Reply, flag, handle complaints |
| 14 | Customers | `CustomersController` | List, visit history, notes, blocked list |
| 15 | Billing and Payments | `BillingController` | Invoices, cash vs online, refunds, daily closing |
| 16 | Reports | `ReportsController` | Revenue, popular services, worker performance, peak hours, home vs salon split |
| 17 | Settings | `ShopSettingsController` | Salon profile, timings, service radius, travel fee rules, cancellation policy, notification templates, payment gateway, branding, language, theme |

**Dynamic services (men/women) data rule:** each service has `gender: men | women | unisex` and `availability: salon | home | both`. The user app filters the catalog with these fields, so owners can change the catalog without an app release.

---

### 12.3 Worker Role

**Bottom navigation:** Home, Jobs, Earnings, Profile.

| # | Screen | Controller | Key content and behaviour |
|---|---|---|---|
| 1 | Worker Home | `WorkerHomeController` | Attendance card, Online/Offline toggle (enabled only after check-in), today's summary, next job card |
| 2 | Attendance Scan | `AttendanceScanController` | Camera scanner, GPS geofence check, mock-location check, optional selfie. Result: "Checked in 9:02 AM ✓" or "Outside salon area" |
| 3 | Attendance History | `AttendanceHistoryController` | Calendar with present/absent/late/leave, daily detail, monthly summary |
| 4 | Leave Request | `LeaveController` | Leave type, dates, reason, status of past requests |
| 5 | Job Request (popup/screen) | `JobRequestController` | 30 s countdown, customer first name, services, distance, ETA, earning, Accept/Reject. Auto-reject on timeout |
| 6 | Jobs List | `JobsController` | Tabs: Upcoming, Ongoing, Completed |
| 7 | Job Detail | `JobDetailController` | Customer name, masked phone, address with map preview, services, instructions, payment mode, kit checklist, Start Navigation |
| 8 | Navigation | `WorkerNavigationController` | Route and ETA, "I'm on the way", live location publishing, call/chat |
| 9 | Arrival and Start QR | `ArrivalQrController` | "I've Arrived" (enabled inside geofence). Large Start QR with expiry countdown. Backup OTP. Auto-update when customer verifies |
| 10 | Service In Progress | `ServiceProgressController` | Timer, service checklist, before photos, add extra service (needs customer approval), pause, report issue |
| 11 | Complete and End QR | `CompleteQrController` | After photos, final bill review, Complete Service, End QR plus backup OTP, auto-update when customer scans |
| 12 | Collect Payment | `CollectPaymentController` | Amount due, "Cash received" or "Paid online ✓" |
| 13 | Review Customer | `ReviewCustomerController` | 1–5 stars, tags (Respectful, Cooperative, Clean space, Safe environment, Late/unavailable), private note, report |
| 14 | Earnings | `EarningsController` | Today/week/month, per-job breakdown (service, commission, tip, travel), payouts, salary slip |
| 15 | Profile | `WorkerProfileController` | Photo, verification badge, skills, rating, documents, bank details, language, theme, logout |

**Worker rules**
- Online toggle is disabled until attendance check-in succeeds.
- Only checked-in and online workers receive job requests.
- Live location is published every 5 to 10 seconds only while a job is active (from "On the way" until "Completed") to save battery.
- Mock location detected → check-in blocked and the owner is alerted.

---

## 13. App 2: User App

One codebase with a build-time/runtime mode in `core/config/app_config.dart`.

```dart
enum AppMode { singleSalon, multiSalon }

abstract class AppConfig {
  // Set via --dart-define or flavor
  static const mode = String.fromEnvironment('APP_MODE', defaultValue: 'single') == 'multi'
      ? AppMode.multiSalon
      : AppMode.singleSalon;

  /// Used in single mode. In multi mode the user selects a salon at runtime.
  static const fixedSalonId = String.fromEnvironment('SALON_ID', defaultValue: '');
}
```

Build commands:

```bash
# Single salon white-label build (one salon's branded app)
flutter run --dart-define=APP_MODE=single --dart-define=SALON_ID=salon_123

# Multi-salon marketplace build
flutter run --dart-define=APP_MODE=multi
```

A `SalonContextService` (permanent) holds the **active salon**. In single mode it is set at startup from `fixedSalonId`. In multi mode it is set when the user opens a salon. All repositories read `salonId` from this service, so screens don't change between modes.

### 13.1 Single Salon View (current priority)

The app opens directly into that salon's storefront. Branding (logo, colors, name) is loaded from the salon profile API.

**Bottom navigation:** Home, Services, Bookings, Offers, Profile.

| # | Screen | Content |
|---|---|---|
| 1 | Splash and Login | Logo, phone + OTP, name/gender/photo on first login, location permission |
| 2 | Home | Address header, notification bell, Men/Women toggle, Visit Salon / Home Service switch, search, banner slider, category icons, popular services, trending hairstyles, top-rated professionals, packages, active booking card with Track |
| 3 | Services List | Category tabs, sub-category chips, service cards (image, name, duration, price, Add), filters, sticky cart bar |
| 4 | Service Detail | Image/video carousel, description, inclusions, products used, duration, price, home charge, before/after, reviews, Add to Cart / Book Now |
| 5 | Hairstyle Gallery | Grid with filters (gender, length, type, occasion), style detail with "Book this style", favorites |
| 6 | Cart | Services, add-ons, coupon, breakdown (subtotal, travel fee, tax, discount, total) |
| 7 | Address (home service) | Saved addresses, add via map pin or GPS, service-area check |
| 8 | Slot and Professional | Date, slots, Any available or specific professional, worker gender preference, instructions |
| 9 | Booking Summary and Payment | Summary, cancellation policy, payment mode, Confirm |
| 10 | Booking Confirmed | Booking ID, summary, Track Order, Add to Calendar |
| 11 | Live Tracking | Status steps, live map, worker card, masked call, chat, share trip, SOS, cancel/reschedule |
| 12 | Arrival Verification | "Your professional has arrived", worker photo, **Scan QR**, OTP fallback |
| 13 | Service In Progress | Timer, services, extra service request approval, chat/call, SOS |
| 14 | Service Completion | **Scan End QR**, OTP fallback, bill summary, raise issue |
| 15 | Payment | Invoice, pay online or confirm cash, tip |
| 16 | Review | Worker stars, tags, comment, photos, service and salon rating |
| 17 | Bookings | Upcoming, Ongoing, Completed, Cancelled. Reschedule, cancel, rebook, invoice |
| 18 | Offers and Loyalty | Coupons, points, referral |
| 19 | Profile | Details, addresses, favorites, payments, notifications, language, theme, help, logout |

### 13.2 Multiple Salon View (marketplace mode, build-ready architecture)

Same screens as single mode, plus a **salon discovery layer** in front.

| # | Extra screen | Content |
|---|---|---|
| 1 | Home (multi) | Location header, search salons/services, nearby salons, top-rated, offers from salons, categories |
| 2 | Salon List | Filter (distance, rating, price, home service available, gender-friendly), sort, map/list toggle |
| 3 | Salon Detail | Cover images, rating, timings, address map, services, staff, gallery, reviews, "Book" |
| 4 | Favorite Salons | Saved salons |

**Behavioural differences**

| Area | Single mode | Multi mode |
|---|---|---|
| Start screen | Main (bottom nav) | Main with discovery Home |
| `salonId` source | `AppConfig.fixedSalonId` | Chosen from Salon List/Detail |
| Branding | Salon's theme applied app-wide | Default platform theme; salon theme only inside Salon Detail |
| Cart | One salon | Cart is locked to one salon. Adding a service from another salon asks to clear the cart |
| Bookings tab | Salon's bookings | All bookings, labelled by salon |
| Reviews | Worker + service + salon | Same, and salon rating feeds the discovery ranking |

**Implementation tip:** `HomeBinding` registers `SingleSalonHomeController` or `MultiSalonHomeController` depending on `AppConfig.mode`. Other features stay identical.

---

## 14. Core Flow: Booking, QR Verification, Review

### 14.1 Booking status machine

```
requested → accepted → on_the_way → arrived → in_progress → completed
     │          │
     ├─ rejected / no_worker_found
     └─ cancelled (by user, shop, or worker before arrival)
```

### 14.2 Sequence

```
USER APP                     BACKEND                      WORKER APP
   │  create booking ───────────►│                              │
   │                             │── job_request (FCM) ────────►│
   │                             │◄──────── accept ─────────────│
   │◄── booking_accepted ────────│                              │
   │                             │◄──── on the way + GPS ───────│
   │◄── live location ───────────│                              │
   │                             │◄── "I've Arrived" (geofence) │
   │                             │── generate START token ─────►│ shows Start QR + OTP
   │  scan START QR / enter OTP ►│                              │
   │                             │ validate token + locations   │
   │◄── "Verified, timer start" ─│── "Customer verified" ──────►│
   │            ... service in progress ...                     │
   │                             │◄── "Complete Service" ───────│
   │                             │── generate END token ───────►│ shows End QR + OTP
   │  scan END QR / enter OTP ──►│                              │
   │◄── completed + payment ─────│── completed ────────────────►│
   │  review worker ────────────►│◄──────── review customer ────│
```

### 14.3 QR token design

The QR code never contains personal data. It carries only a short-lived signed token created by the backend.

```json
{
  "t": "start",            // "start" | "end"
  "b": "BKG_10293",        // booking id
  "n": "a8f3c1",           // one-time nonce
  "e": 1767225600,         // expiry (unix seconds), about 3 minutes
  "s": "<HMAC signature>"
}
```

Rules:
- Generated **only by the backend** after the worker's "Arrived" request passes the geofence check (about 100 m from the booking address).
- One-time use, and it expires in about 3 minutes. The worker can tap **Regenerate**.
- The user app sends the scanned token plus its own GPS to `POST /bookings/{id}/verify-start`. The backend checks signature, expiry, nonce, booking ownership, and that the user's location is near the booking address.
- Fallback: a 4-digit OTP that is valid for the same window, with a limited number of attempts.
- Start QR starts the billable timer. End QR stops it.

### 14.4 Reviews (both sides, after completion)

| Direction | Fields |
|---|---|
| User → Worker | Stars (1–5), tags (Punctual, Professional, Skilled, Hygienic, Polite), comment, photos, service rating, salon rating |
| Worker → User | Stars (1–5), tags (Respectful, Cooperative, Clean space, Safe environment, Late/unavailable), private note to owner, optional report |

Rules: reviews open only after the End QR is verified. Each side can submit or skip. Worker→user ratings are visible only to the shop and platform, not to other customers. Low ratings (≤2) raise an alert on the Owner dashboard.

### 14.5 Safety features
- Masked calling (no real numbers shown)
- SOS button on tracking and in-progress screens (notifies owner and emergency contact)
- Trip sharing link
- Verified-worker badge and worker gender preference
- Only the worker whose QR was scanned can start the job

---

## 15. Attendance Flow (QR + GPS)

1. **Owner** opens *Attendance QR* → app displays the salon QR (static, or rotating every 30–60 s for anti-sharing) and sets the geofence (lat, lng, radius, e.g. 50–100 m).
2. **Worker** taps *Scan QR to Check In*.
3. App checks, in order: permission → mock location → GPS accuracy → QR validity → distance from salon ≤ radius → (optional) selfie.
4. Calls `POST /attendance/check-in` with `{qrToken, lat, lng, accuracy, deviceId, selfie?}`.
5. Backend validates again (never trust the client alone) and records the time. Late marks are computed from the shift start.
6. Worker's **Online** toggle becomes enabled.
7. **Check-out:** QR scan at the salon, or auto check-out after the last job is completed (field workers). Break start/end are logged.
8. Payroll uses: present days, late marks, overtime, commission from salon jobs and home jobs, and tips.

---

## 16. Data Models and Enums

### Enums (`core/config/app_enums.dart`)

```dart
enum UserRole { shop, worker, customer }
enum Gender { men, women, unisex }
enum ServiceAvailability { salon, home, both }
enum OrderType { salon, home }
enum BookingStatus {
  requested, accepted, onTheWay, arrived, inProgress,
  completed, cancelled, rejected
}
enum PaymentMode { upi, card, wallet, cash }
enum PaymentStatus { pending, paid, refunded }
enum AttendanceStatus { present, absent, late, onLeave, halfDay }
enum LeaveStatus { pending, approved, rejected }
enum QrType { start, end }
```

### Main models

| Model | Key fields |
|---|---|
| `UserModel` | id, name, phone, gender, photo, role, salonId |
| `SalonModel` | id, name, logo, cover, theme, address, lat, lng, timings, serviceRadiusKm, rating |
| `ServiceModel` | id, name, categoryId, gender, availability, price, homePrice, durationMin, images, description, isActive, eligibleWorkerIds |
| `CategoryModel` | id, name, icon, gender, order |
| `HairstyleModel` | id, title, images, tags, gender, length, hairType, linkedServiceId, isFeatured |
| `PackageModel` | id, name, serviceIds, price, validity |
| `AddressModel` | id, label, line1, landmark, lat, lng |
| `CartModel` | salonId, items, couponCode, subtotal, travelFee, tax, discount, total |
| `BookingModel` | id, salonId, customer, worker, orderType, services, address, slotStart, status, timeline, payment, startedAt, endedAt |
| `QrTokenModel` | token, type, expiresAt, otp |
| `WorkerModel` | id, name, photo, skills, rating, isVerified, isOnline, lastLocation |
| `AttendanceModel` | id, workerId, date, checkIn, checkOut, breaks, status, lat, lng |
| `LeaveModel` | id, workerId, type, from, to, reason, status |
| `ReviewModel` | id, bookingId, fromId, toId, direction, stars, tags, comment, photos |
| `EarningModel` | bookingId, serviceAmount, commission, tip, travelAllowance, date |

---

## 17. API Endpoint List

All paths are relative to `ApiConstants.baseUrl`. Authenticated routes need `Authorization: Bearer <token>`.

### Auth (both apps)
| Method | Path | Purpose |
|---|---|---|
| POST | `/auth/send-otp` | Send OTP |
| POST | `/auth/verify-otp` | Verify OTP, returns tokens + role |
| POST | `/auth/refresh` | Refresh access token |
| POST | `/auth/logout` | Logout, remove FCM token |
| POST | `/device/fcm-token` | Register FCM token |
| GET | `/app/version` | Min/latest version for update service |

### Catalog (user + shop)
| Method | Path | Purpose |
|---|---|---|
| GET | `/salons` | List salons (multi mode) with filters |
| GET | `/salons/{id}` | Salon profile, branding, timings |
| GET | `/salons/{id}/categories?gender=` | Categories |
| GET | `/salons/{id}/services?gender=&availability=` | Services |
| GET | `/salons/{id}/hairstyles` | Gallery |
| GET | `/salons/{id}/packages` | Packages and offers |
| GET | `/salons/{id}/workers` | Professionals |
| POST/PUT/DELETE | `/shop/services` , `/shop/services/{id}` | Service CRUD (shop) |
| POST/PUT/DELETE | `/shop/hairstyles`, `/shop/packages` | Gallery and package CRUD (shop) |

### Booking (user)
| Method | Path | Purpose |
|---|---|---|
| GET | `/slots?salonId=&date=&serviceIds=&workerId=` | Available slots |
| POST | `/cart/price` | Price calculation (travel fee, tax, coupon) |
| POST | `/bookings` | Create booking |
| GET | `/bookings?status=` | My bookings |
| GET | `/bookings/{id}` | Detail and timeline |
| POST | `/bookings/{id}/cancel` | Cancel |
| POST | `/bookings/{id}/reschedule` | Reschedule |
| POST | `/bookings/{id}/verify-start` | Verify Start QR/OTP |
| POST | `/bookings/{id}/verify-end` | Verify End QR/OTP |
| POST | `/bookings/{id}/extra-service/respond` | Approve/reject extra service |
| POST | `/bookings/{id}/pay` | Online payment / confirm cash |
| POST | `/bookings/{id}/review` | Review worker/service/salon |
| GET/POST | `/addresses` | Saved addresses |
| GET | `/offers`, `/loyalty` | Coupons and points |

### Worker
| Method | Path | Purpose |
|---|---|---|
| POST | `/attendance/check-in` | QR + GPS check-in |
| POST | `/attendance/check-out` | Check-out |
| POST | `/attendance/break` | Start/end break |
| GET | `/attendance/history?month=` | History |
| POST/GET | `/leaves` | Apply / list leave |
| PUT | `/worker/availability` | Online/offline |
| POST | `/worker/location` | Live location (also via socket) |
| GET | `/worker/jobs?status=` | Jobs |
| POST | `/jobs/{id}/accept` , `/jobs/{id}/reject` | Respond to request |
| POST | `/jobs/{id}/status` | on_the_way / arrived |
| POST | `/jobs/{id}/generate-start-qr` | Start QR (after geofence check) |
| POST | `/jobs/{id}/generate-end-qr` | End QR |
| POST | `/jobs/{id}/photos` | Before/after photos |
| POST | `/jobs/{id}/extra-service` | Request extra service |
| POST | `/jobs/{id}/review-customer` | Review customer |
| GET | `/worker/earnings?range=` | Earnings |

### Shop
| Method | Path | Purpose |
|---|---|---|
| GET | `/shop/dashboard` | Dashboard numbers |
| GET | `/shop/orders?status=&type=` | Orders |
| POST | `/shop/orders/{id}/assign` | Assign/reassign worker |
| GET | `/shop/workers/live` | Live positions |
| CRUD | `/shop/staff` | Staff management |
| GET/PUT | `/shop/attendance-qr` | Salon QR + geofence settings |
| GET | `/shop/attendance?date=` | Attendance dashboard |
| PUT | `/shop/leaves/{id}` | Approve/reject leave |
| GET | `/shop/payroll?month=` | Payroll |
| GET | `/shop/reviews`, `/shop/customers`, `/shop/billing`, `/shop/reports` | Management data |
| GET/PUT | `/shop/settings` | Settings |

### Realtime channels (WebSocket / Firebase)
- `booking:{id}` for status changes, worker location, QR verified events.
- `shop:{salonId}:workers` for live worker positions on the owner map.

---

## 18. Permissions and Platform Setup

| Permission | Used for | App |
|---|---|---|
| Location (while in use) | Addresses, geofence check | User, Worker |
| Background location | Live job tracking | Worker |
| Camera | QR scan, photos, selfie | Both |
| Notifications | FCM alerts | Both |
| Photos/storage | Gallery uploads | Shop, Worker |
| Phone call | Masked call via url_launcher | Both |

**Android:** foreground service notification for live tracking (Android 10+ background location), `google_maps` API key, FCM `google-services.json`.
**iOS:** usage descriptions in `Info.plist` for camera, location (when in use and always), photo library. Enable Background Modes (Location updates, Remote notifications).

**Flavors:** `dev`, `staging`, `prod` with separate `BASE_URL`, Firebase projects, and app ids. The user app additionally supports `single` and `multi` modes via `--dart-define`.

---

## 19. Naming and Coding Conventions

| Item | Rule | Example |
|---|---|---|
| Files | `snake_case.dart` | `orders_controller.dart` |
| Classes | `PascalCase` | `OrdersController` |
| Routes | kebab-case path strings, constants in `AppRoutes` | `'/worker/job-detail'` |
| Rx variables | Plain nouns, `.obs` | `final bookings = <BookingModel>[].obs;` |
| Translation keys | `snake_case` | `'complete_service'` |
| Assets | Listed in `AppAssets`, never raw paths in views | `AppAssets.logo` |
| Sizes and spacing | `AppDimens` only | `AppDimens.padding16` |

**Rules**
1. No API calls in views. No `BuildContext` in controllers.
2. Every list/detail screen handles four states: loading, error (with retry), empty, success. Use `app_state_widgets.dart` and `empty_state_widget.dart`.
3. Every controller extends `BaseController` and uses `safeCall`.
4. Dispose controllers, timers (QR countdown, job request countdown), and stream subscriptions in `onClose()`.
5. Use `Get.lazyPut` with `fenix: true` for feature controllers, `Get.put(permanent: true)` only for core services.
6. Never store tokens in plain `GetStorage`; use `flutter_secure_storage`.
7. Add a unit test for each controller's main logic and for the geofence math in `location_utils.dart`.

---

## 20. Development Roadmap

| Phase | Scope | Apps |
|---|---|---|
| **0. Foundation** | Folder structure, `init_app`, theme (light/dark), localization (en/hi), routing + middleware, base classes, Dio + interceptor, session, notification, update service | Both |
| **1. Auth** | Splash, login/OTP, role routing, profile setup | Both |
| **2. Catalog** | Shop: services, categories, gallery CRUD. User: home, services, detail, gallery (single salon) | Both |
| **3. Attendance** | Shop: attendance QR + geofence, dashboard, leave approval. Worker: scan check-in, history, leave | Manager |
| **4. Booking** | User: cart, address, slots, summary, payment. Shop: orders, assign worker. Worker: job request, jobs, detail | Both |
| **5. Live service** | Live tracking, navigation, arrival Start QR, in-progress, End QR, completion, payment collection | Both |
| **6. Reviews and earnings** | Two-way reviews, worker earnings, payroll, reports | Both |
| **7. Engagement** | Offers, loyalty, referral, favorites, push campaigns | User, Shop |
| **8. Multi-salon mode** | Salon list/detail, favorites, locked cart, discovery Home | User |
| **9. Hardening** | Mock-location, rate limits, SOS, analytics, crash reporting, QA, store release | Both |

### Definition of done for each screen
- Works in light and dark theme.
- All text uses `.tr` and works in English and Hindi.
- Has loading, empty, and error states.
- Controller disposes its resources.
- Tested on a small phone (360 dp wide) and a large phone.

---

*End of document.*
