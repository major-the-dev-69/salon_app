import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_rating_bar.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/review_controller.dart';

class ReviewView extends BaseView<ReviewController> {
  const ReviewView({super.key});

  @override
  String get title => 'rate_worker'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(
      () => ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Text(
            'rate_worker'.tr,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppDimens.spaceSmall),
          AppRatingBar(
            rating: controller.stars.value.toDouble(),
            onRatingChanged: (v) => controller.stars.value = v,
            starSize: 36,
          ),
          SizedBox(height: AppDimens.spaceMedium),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.availableTags.map((tag) {
              return FilterChip(
                label: Text(tag),
                selected: controller.selectedTags.contains(tag),
                onSelected: (_) => controller.toggleTag(tag),
              );
            }).toList(),
          ),
          SizedBox(height: AppDimens.spaceMedium),
          TextField(
            controller: controller.commentController,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Write a review...'),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.submit,
            child: Text('submit_review'.tr),
          ),
          SizedBox(height: AppDimens.spaceSmall),
          TextButton(
            onPressed: () => Get.offAllNamed(AppRoutes.main),
            child: Text('skip'.tr),
          ),
        ],
      ),
    );
  }
}
