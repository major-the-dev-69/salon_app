import 'package:get/get.dart';

import '../components/app_snack_bar.dart';
import '../core/error/app_exception.dart';
import '../core/error/validation_error_exception.dart';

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
