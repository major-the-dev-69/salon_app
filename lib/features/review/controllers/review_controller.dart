import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../repository/review_repository.dart';

class ReviewController extends BaseController {
  ReviewController(this._repo);
  final ReviewRepository _repo;

  final stars = 5.obs;
  final serviceRating = 5.obs;
  final salonRating = 5.obs;
  final selectedTags = <String>[].obs;
  final commentController = TextEditingController();

  final availableTags = const [
    'Punctual',
    'Professional',
    'Skilled',
    'Hygienic',
    'Polite',
  ];

  late final String bookingId;

  @override
  void onInit() {
    super.onInit();
    bookingId = Get.arguments?.toString() ?? '';
  }

  void toggleTag(String tag) {
    if (selectedTags.contains(tag)) {
      selectedTags.remove(tag);
    } else {
      selectedTags.add(tag);
    }
  }

  Future<void> submit() async {
    await safeCall(() async {
      await _repo.submitReview(
        bookingId: bookingId,
        stars: stars.value,
        tags: selectedTags.toList(),
        comment: commentController.text.trim(),
        serviceRating: serviceRating.value,
        salonRating: salonRating.value,
      );
      Get.offAllNamed(AppRoutes.main);
    });
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}
