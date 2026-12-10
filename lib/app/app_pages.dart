import 'package:get/get.dart';

import '../features/address/bindings/address_binding.dart';
import '../features/address/views/address_view.dart';
import '../features/arrival_verification/bindings/arrival_verification_binding.dart';
import '../features/arrival_verification/views/arrival_verification_view.dart';
import '../features/auth/bindings/auth_binding.dart';
import '../features/auth/views/login_view.dart';
import '../features/auth/views/otp_view.dart';
import '../features/booking_confirmed/bindings/booking_confirmed_binding.dart';
import '../features/booking_confirmed/views/booking_confirmed_view.dart';
import '../features/booking_summary/bindings/booking_summary_binding.dart';
import '../features/booking_summary/views/booking_summary_view.dart';
import '../features/bookings/bindings/bookings_binding.dart';
import '../features/bookings/views/bookings_view.dart';
import '../features/cart/bindings/cart_binding.dart';
import '../features/cart/views/cart_view.dart';
import '../features/favorites/bindings/favorites_binding.dart';
import '../features/favorites/views/favorites_view.dart';
import '../features/hairstyle_gallery/bindings/hairstyle_gallery_binding.dart';
import '../features/hairstyle_gallery/views/hairstyle_gallery_view.dart';
import '../features/home/bindings/home_binding.dart';
import '../features/home/views/main_view.dart';
import '../features/live_tracking/bindings/live_tracking_binding.dart';
import '../features/live_tracking/views/live_tracking_view.dart';
import '../features/offers_loyalty/bindings/offers_loyalty_binding.dart';
import '../features/offers_loyalty/views/offers_loyalty_view.dart';
import '../features/payment/bindings/payment_binding.dart';
import '../features/payment/views/payment_view.dart';
import '../features/profile/bindings/profile_binding.dart';
import '../features/profile/views/profile_view.dart';
import '../features/review/bindings/review_binding.dart';
import '../features/review/views/review_view.dart';
import '../features/salon_detail/bindings/salon_detail_binding.dart';
import '../features/salon_detail/views/salon_detail_view.dart';
import '../features/salon_list/bindings/salon_list_binding.dart';
import '../features/salon_list/views/salon_list_view.dart';
import '../features/service_completion/bindings/service_completion_binding.dart';
import '../features/service_completion/views/service_completion_view.dart';
import '../features/service_detail/bindings/service_detail_binding.dart';
import '../features/service_detail/views/service_detail_view.dart';
import '../features/service_in_progress/bindings/service_in_progress_binding.dart';
import '../features/service_in_progress/views/service_in_progress_view.dart';
import '../features/services/bindings/services_binding.dart';
import '../features/services/views/services_view.dart';
import '../features/slot_selection/bindings/slot_selection_binding.dart';
import '../features/slot_selection/views/slot_selection_view.dart';
import '../features/splash/bindings/splash_binding.dart';
import '../features/splash/views/splash_view.dart';
import 'app_middleware.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.otp,
      page: () => const OtpView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.salonList,
      page: () => const SalonListView(),
      binding: SalonListBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.salonDetail,
      page: () => const SalonDetailView(),
      binding: SalonDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.services,
      page: () => const ServicesView(),
      binding: ServicesBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.serviceDetail,
      page: () => const ServiceDetailView(),
      binding: ServiceDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.gallery,
      page: () => const HairstyleGalleryView(),
      binding: HairstyleGalleryBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: CartBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.address,
      page: () => const AddressView(),
      binding: AddressBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.slot,
      page: () => const SlotSelectionView(),
      binding: SlotSelectionBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.summary,
      page: () => const BookingSummaryView(),
      binding: BookingSummaryBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.confirmed,
      page: () => const BookingConfirmedView(),
      binding: BookingConfirmedBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.tracking,
      page: () => const LiveTrackingView(),
      binding: LiveTrackingBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.arrivalVerify,
      page: () => const ArrivalVerificationView(),
      binding: ArrivalVerificationBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.inProgress,
      page: () => const ServiceInProgressView(),
      binding: ServiceInProgressBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.completionVerify,
      page: () => const ServiceCompletionView(),
      binding: ServiceCompletionBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.payment,
      page: () => const PaymentView(),
      binding: PaymentBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.review,
      page: () => const ReviewView(),
      binding: ReviewBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.bookings,
      page: () => const BookingsView(),
      binding: BookingsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.offers,
      page: () => const OffersLoyaltyView(),
      binding: OffersLoyaltyBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.favorites,
      page: () => const FavoritesView(),
      binding: FavoritesBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
