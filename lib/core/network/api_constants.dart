abstract class ApiConstants {
  static const baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.example.com/v1',
  );
  static const connectTimeout = Duration(seconds: 20);
  static const receiveTimeout = Duration(seconds: 20);

  // Auth
  static const sendOtp = '/auth/send-otp';
  static const verifyOtp = '/auth/verify-otp';
  static const refreshToken = '/auth/refresh';
  static const logout = '/auth/logout';
  static const profile = '/auth/profile';
  static const fcmToken = '/device/fcm-token';
  static const appVersion = '/app/version';

  // Catalog (user)
  static const salons = '/salons';
  static String salonDetail(String id) => '/salons/$id';
  static String salonCategories(String id) => '/salons/$id/categories';
  static String salonServices(String id) => '/salons/$id/services';
  static String salonHairstyles(String id) => '/salons/$id/hairstyles';
  static String salonPackages(String id) => '/salons/$id/packages';
  static String salonWorkers(String id) => '/salons/$id/workers';

  // Booking & Cart (user)
  static const slots = '/slots';
  static const cartPrice = '/cart/price';
  static const bookings = '/bookings';
  static String bookingDetail(String id) => '/bookings/$id';
  static String cancelBooking(String id) => '/bookings/$id/cancel';
  static String rescheduleBooking(String id) => '/bookings/$id/reschedule';
  static String verifyStartQr(String id) => '/bookings/$id/verify-start';
  static String verifyEndQr(String id) => '/bookings/$id/verify-end';
  static String respondExtraService(String id) =>
      '/bookings/$id/extra-service/respond';
  static String payBooking(String id) => '/bookings/$id/pay';
  static String reviewBooking(String id) => '/bookings/$id/review';

  // Addresses, Offers, Loyalty, Favorites
  static const addresses = '/addresses';
  static String deleteAddress(String id) => '/addresses/$id';
  static const offers = '/offers';
  static const loyalty = '/loyalty';
  static const favorites = '/favorites';
}
