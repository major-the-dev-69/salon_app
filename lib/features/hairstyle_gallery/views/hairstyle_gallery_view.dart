import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/hairstyle_gallery_controller.dart';

class HairstyleGalleryView extends BaseView<HairstyleGalleryController> {
  const HairstyleGalleryView({super.key});

  @override
  String get title => 'hairstyle_gallery'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.hairstyles.isEmpty) {
        return const AppLoadingState();
      }
      if (controller.errorMessage.value != null &&
          controller.hairstyles.isEmpty) {
        return AppErrorState(
          message: controller.errorMessage.value!,
          onRetry: controller.fetchGallery,
        );
      }
      if (controller.hairstyles.isEmpty) {
        return EmptyStateWidget(title: 'no_services'.tr);
      }

      return GridView.builder(
        padding: EdgeInsets.all(AppDimens.padding16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: controller.hairstyles.length,
        itemBuilder: (_, index) {
          final style = controller.hairstyles[index];
          return Card(
            child: Padding(
              padding: EdgeInsets.all(AppDimens.padding12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    style.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${style.length} • ${style.hairType}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
