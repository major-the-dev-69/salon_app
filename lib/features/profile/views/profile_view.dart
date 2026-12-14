import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends BaseView<ProfileController> {
  const ProfileView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Color get _deepPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.45)!;

  Locale get _safeCurrentLocale => Get.locale?.languageCode == 'hi'
      ? const Locale('hi', 'IN')
      : const Locale('en', 'US');

  @override
  Widget buildBody(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
        final user = controller.session.currentUser.value;
        final borderColor = isDark
            ? colorScheme.secondary.withValues(alpha: 0.2)
            : colorScheme.outlineVariant.withValues(alpha: 0.7);

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                16.dp,
                topPadding + 16.dp,
                16.dp,
                24.dp,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colorScheme.primary, _deepPrimary],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(3.dp),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.dp),
                      border: Border.all(
                        color: colorScheme.secondary.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                    child: baseImage(
                      user?.photo ??
                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80',
                      width: 64.dp,
                      height: 64.dp,
                      radius: 6.dp,
                    ),
                  ),
                  SizedBox(width: 14.dp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name.isNotEmpty == true ? user!.name : 'Guest',
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        SizedBox(height: 3.dp),
                        Text(
                          user?.phone.isNotEmpty == true
                              ? '+91 ${user!.phone}'
                              : 'Hair Beauty Member',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 13.sp,
                            color: colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.dp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(8.dp),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        _buildActionTile(
                          icon: AppAssets.locationIcon,
                          title: 'saved_addresses'.tr,
                          onTap: () => Get.toNamed(AppRoutes.address),
                        ),
                        Divider(
                          height: 1,
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                        _buildActionTile(
                          icon: AppAssets.heartIcon,
                          title: 'favorites'.tr,
                          onTap: () => Get.toNamed(AppRoutes.favorites),
                        ),
                        Divider(
                          height: 1,
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                        ListTile(
                          leading: _buildTileIcon(AppAssets.globalIcon),
                          title: Text(
                            'language'.tr,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: DropdownButton<Locale>(
                            value: _safeCurrentLocale,
                            underline: const SizedBox.shrink(),
                            borderRadius: BorderRadius.circular(8.dp),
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
                        Divider(
                          height: 1,
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.4,
                          ),
                        ),
                        ListTile(
                          leading: _buildTileIcon(AppAssets.moonIcon),
                          title: Text(
                            'theme'.tr,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: DropdownButton<ThemeMode>(
                            value: controller.themeService.themeMode,
                            underline: const SizedBox.shrink(),
                            borderRadius: BorderRadius.circular(8.dp),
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
                      ],
                    ),
                  ),
                  SizedBox(height: 20.dp),
                  baseButton(
                    'logout'.tr,
                    isOutlined: true,
                    borderRadius: 8.dp,
                    onTap: controller.logout,
                    icon: baseIcon(
                      AppAssets.logoutIcon,
                      size: 18.dp,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTileIcon(IconData icon) {
    return Container(
      padding: EdgeInsets.all(8.dp),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6.dp),
      ),
      child: baseIcon(icon, size: 18.dp, color: colorScheme.primary),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: _buildTileIcon(icon),
      title: Text(
        title,
        style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: baseIcon(
        AppAssets.arrowRightIcon,
        size: 16.dp,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
