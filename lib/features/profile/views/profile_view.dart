import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends BaseView<ProfileController> {
  const ProfileView({super.key});

  @override
  String get title => 'profile'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      final user = controller.session.currentUser.value;
      return ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user?.name.isNotEmpty == true ? user!.name : 'Guest'),
              subtitle: Text(user?.phone ?? ''),
            ),
          ),
          SizedBox(height: AppDimens.spaceMedium),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text('saved_addresses'.tr),
            onTap: () => Get.toNamed(AppRoutes.address),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: Text('favorites'.tr),
            onTap: () => Get.toNamed(AppRoutes.favorites),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text('language'.tr),
            trailing: DropdownButton<Locale>(
              value: Get.locale ?? const Locale('en', 'US'),
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(
                  value: Locale('en', 'US'),
                  child: Text('English'),
                ),
                DropdownMenuItem(
                  value: Locale('hi', 'IN'),
                  child: Text('हिंदी'),
                ),
              ],
              onChanged: (locale) {
                if (locale != null) controller.setLocale(locale);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text('theme'.tr),
            trailing: DropdownButton<ThemeMode>(
              value: controller.themeService.themeMode,
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text('system_mode'.tr),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text('light_mode'.tr),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text('dark_mode'.tr),
                ),
              ],
              onChanged: (mode) {
                if (mode != null) controller.setTheme(mode);
              },
            ),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          OutlinedButton(
            onPressed: controller.logout,
            child: Text('logout'.tr),
          ),
        ],
      );
    });
  }
}
