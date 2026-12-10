import 'dart:async';

import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../repository/service_in_progress_repository.dart';

class ServiceInProgressController extends BaseController {
  ServiceInProgressController(this._repo);
  final ServiceInProgressRepository _repo;

  final elapsedSeconds = 0.obs;
  Timer? _timer;
  late final String bookingId;

  @override
  void onInit() {
    super.onInit();
    bookingId = Get.arguments?.toString() ?? '';
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => elapsedSeconds.value++,
    );
  }

  String get formattedTimer {
    final m = (elapsedSeconds.value ~/ 60).toString().padLeft(2, '0');
    final s = (elapsedSeconds.value % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> respondExtraService(String requestId, bool approve) async {
    await safeCall(() async {
      await _repo.respondExtraService(
        bookingId: bookingId,
        requestId: requestId,
        approve: approve,
      );
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
