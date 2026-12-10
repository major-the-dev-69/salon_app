import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/favorites_controller.dart';

class FavoritesView extends BaseView<FavoritesController> {
  const FavoritesView({super.key});

  @override
  String get title => 'favorites'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.favorites.isEmpty) {
        return const AppLoadingState();
      }
      if (controller.errorMessage.value != null &&
          controller.favorites.isEmpty) {
        return AppErrorState(
          message: controller.errorMessage.value!,
          onRetry: controller.fetchFavorites,
        );
      }
      if (controller.favorites.isEmpty) {
        return EmptyStateWidget(title: 'no_favorites'.tr);
      }
      return ListView.separated(
        padding: EdgeInsets.all(AppDimens.padding16),
        itemCount: controller.favorites.length,
        separatorBuilder: (_, _) => SizedBox(height: AppDimens.spaceSmall),
        itemBuilder: (_, index) {
          final salon = controller.favorites[index];
          return Card(
            child: ListTile(
              title: Text(salon.name),
              subtitle: Text(salon.address),
              trailing: Text('★ ${salon.rating.toStringAsFixed(1)}'),
            ),
          );
        },
      );
    });
  }
}
